import 'dart:async';

import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class PersonalExpenseImportRemoteDatasource {
  Future<String> getAccountCurrency();
  Future<ExpenseImportPreview> previewImport(List<ExpenseImportRow> rows);
  Future<ExpenseImportResult> importExpenses(
    List<ExpenseImportRow> rows, {
    required int failedRows,
  });
}

/// Talks to `public.import_personal_expenses_csv`. The owner is resolved on
/// the server from `auth.uid()`; no user id is ever sent from the client.
class PersonalExpenseImportRemoteDatasourceImpl
    implements PersonalExpenseImportRemoteDatasource {
  static const _rpc = 'import_personal_expenses_csv';
  static const _timeout = Duration(seconds: 90);

  final SupabaseClient supabaseClient;

  PersonalExpenseImportRemoteDatasourceImpl({required this.supabaseClient});

  @override
  Future<String> getAccountCurrency() async {
    final authUser = supabaseClient.auth.currentUser;
    if (authUser == null) {
      throw const ExpenseImportException(
        'Your session has expired. Please sign in again.',
      );
    }
    try {
      final row = await supabaseClient
          .from('users')
          .select('currency_code')
          .eq('auth_user_id', authUser.id)
          .maybeSingle()
          .timeout(_timeout);
      final code = (row?['currency_code'] as String?)?.trim().toUpperCase();
      if (code == null || code.isEmpty) {
        throw const ExpenseImportException(
          'Could not find the currency configured for your account.',
        );
      }
      return code;
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<ExpenseImportPreview> previewImport(
    List<ExpenseImportRow> rows,
  ) async {
    final json = await _call(rows, dryRun: true);
    final rowInfo = (json['rows'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return ExpenseImportPreview(
      rowsToImport: rowInfo.where((r) => r['duplicate'] != true).length,
      alreadyImportedRows: rowInfo
          .where((r) => r['duplicate'] == true)
          .map((r) => (r['row_no'] as num).toInt())
          .toList(),
      existingCategories: _strings(json['existing_categories']),
      newCategories: _strings(json['new_categories']),
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      resolvedCategories: {
        for (final r in rowInfo)
          (r['row_no'] as num).toInt(): r['category'] as String? ?? '',
      },
    );
  }

  @override
  Future<ExpenseImportResult> importExpenses(
    List<ExpenseImportRow> rows, {
    required int failedRows,
  }) async {
    final json = await _call(rows, dryRun: false);
    return ExpenseImportResult(
      imported: (json['imported'] as num?)?.toInt() ?? 0,
      skippedDuplicates: (json['skipped_duplicates'] as num?)?.toInt() ?? 0,
      createdCategories: _strings(json['created_categories']),
      failedRows: failedRows,
    );
  }

  Future<Map<String, dynamic>> _call(
    List<ExpenseImportRow> rows, {
    required bool dryRun,
  }) async {
    if (supabaseClient.auth.currentUser == null) {
      throw const ExpenseImportException(
        'Your session has expired. Please sign in again.',
      );
    }
    final dateFormat = DateFormat('yyyy-MM-dd');
    final payload = rows
        .map(
          (r) => {
            'row_no': r.rowNumber,
            'expense_date': dateFormat.format(r.date),
            'expense_time': r.time,
            'category': r.category,
            'amount': r.amount,
            'currency': r.currency,
            'description': r.description,
          },
        )
        .toList();
    try {
      final response = await supabaseClient
          .rpc(_rpc, params: {'p_rows': payload, 'p_dry_run': dryRun})
          .timeout(_timeout);
      return Map<String, dynamic>.from(response as Map);
    } catch (e) {
      throw _mapError(e, duringImport: !dryRun);
    }
  }

  List<String> _strings(dynamic value) =>
      (value as List<dynamic>? ?? []).map((e) => e.toString()).toList();

  ExpenseImportException _mapError(Object e, {bool duringImport = false}) {
    if (e is ExpenseImportException) return e;

    const retryHint =
        ' It is safe to try again — rows that were already imported will be skipped.';

    if (e is PostgrestException) {
      final message = e.message;
      String strip(String code) =>
          message.replaceFirst('$code:', '').trim();

      if (message.startsWith('CURRENCY_MISMATCH')) {
        return ExpenseImportException(strip('CURRENCY_MISMATCH'));
      }
      if (message.startsWith('INVALID_ROW')) {
        return ExpenseImportException(strip('INVALID_ROW'));
      }
      if (message.startsWith('EMPTY_IMPORT')) {
        return ExpenseImportException(strip('EMPTY_IMPORT'));
      }
      if (message.startsWith('TOO_MANY_ROWS')) {
        return ExpenseImportException(strip('TOO_MANY_ROWS'));
      }
      if (message.startsWith('FORBIDDEN') ||
          message.startsWith('NOT_AUTHENTICATED') ||
          message.startsWith('PROFILE_NOT_FOUND') ||
          e.code == '42501' ||
          e.code == '28000' ||
          e.code == 'PGRST301') {
        return const ExpenseImportException(
          'You are not authorised to import personal expenses. '
          'Please sign in again with your owner account.',
        );
      }
      return ExpenseImportException(
        'The server could not process the import (${e.code ?? 'error'}).'
        '${duringImport ? retryHint : ''}',
      );
    }
    if (e is AuthException) {
      return const ExpenseImportException(
        'Your session has expired. Please sign in again.',
      );
    }

    final text = e.toString();
    if (e is TimeoutException ||
        text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection closed') ||
        text.contains('Network is unreachable')) {
      return ExpenseImportException(
        'Network connection lost. Check your internet connection.'
        '${duringImport ? retryHint : ''}',
      );
    }
    return ExpenseImportException(
      'Something went wrong while importing.${duringImport ? retryHint : ''}',
    );
  }
}
