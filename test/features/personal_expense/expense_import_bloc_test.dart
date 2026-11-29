import 'dart:convert';

import 'package:bizos/features/personal_expense/domain/entities/expense_import_entities.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_import_repository.dart';
import 'package:bizos/features/personal_expense/domain/usecases/import_personal_expenses_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/parse_expense_csv_usecase.dart';
import 'package:bizos/features/personal_expense/domain/usecases/preview_expense_import_usecase.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_event.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/expense_import_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements PersonalExpenseImportRepository {
  List<ExpenseImportRow>? imported;

  @override
  Future<String> getAccountCurrency() async => 'INR';

  @override
  Future<ExpenseImportPreview> previewImport(List<ExpenseImportRow> rows) async =>
      ExpenseImportPreview(
        rowsToImport: rows.length,
        alreadyImportedRows: const [],
        existingCategories: const ['Food'],
        newCategories: const ['Gaming'],
        totalAmount: rows.fold(0, (s, r) => s + r.amountValue),
        resolvedCategories: {for (final r in rows) r.rowNumber: r.category},
      );

  @override
  Future<ExpenseImportResult> importExpenses(
    List<ExpenseImportRow> rows, {
    required int failedRows,
  }) async {
    imported = rows;
    return ExpenseImportResult(
      imported: rows.length,
      skippedDuplicates: 0,
      createdCategories: const ['Gaming'],
      failedRows: failedRows,
    );
  }
}

ExpenseImportBloc _bloc(_FakeRepo repo) => ExpenseImportBloc(
  parseUseCase: ParseExpenseCsvUseCase(),
  previewUseCase: PreviewExpenseImportUseCase(repository: repo),
  importUseCase: ImportPersonalExpensesUseCase(repository: repo),
);

void main() {
  test('file → preview → confirm imports only valid rows', () async {
    final repo = _FakeRepo();
    final bloc = _bloc(repo);
    bloc.add(
      ExpenseCsvFileSelected(
        fileName: 'x.csv',
        bytes: utf8.encode(
          'Date,Category,Amount,Currency\n'
          '2024-01-01,Food,10,INR\n'
          '2024-01-02,Gaming,20,INR\n'
          'bad,Food,10,INR\n',
        ),
      ),
    );
    final preview = await bloc.stream.firstWhere(
      (s) => s is ExpenseImportPreviewReady,
    ) as ExpenseImportPreviewReady;
    expect(preview.parsed.validRows.length, 2);
    expect(preview.parsed.errors.single.rowNumber, 4);
    expect(preview.canImport, isTrue);

    bloc.add(const ExpenseImportConfirmed());
    final done = await bloc.stream.firstWhere(
      (s) => s is ExpenseImportSuccess,
    ) as ExpenseImportSuccess;
    expect(done.result.imported, 2);
    expect(done.result.failedRows, 1);
    expect(repo.imported!.map((r) => r.rowNumber), [2, 3]);
    await bloc.close();
  });

  test('currency mismatch blocks import entirely', () async {
    final repo = _FakeRepo();
    final bloc = _bloc(repo);
    bloc.add(
      ExpenseCsvFileSelected(
        fileName: 'x.csv',
        bytes: utf8.encode(
          'Date,Category,Amount,Currency\n'
          '2024-01-01,Food,10,INR\n'
          '2024-01-02,Food,10,USD\n',
        ),
      ),
    );
    final preview = await bloc.stream.firstWhere(
      (s) => s is ExpenseImportPreviewReady,
    ) as ExpenseImportPreviewReady;
    expect(preview.parsed.hasCurrencyMismatch, isTrue);
    expect(preview.canImport, isFalse);

    bloc.add(const ExpenseImportConfirmed());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(repo.imported, isNull);
    await bloc.close();
  });

  test('missing columns surfaces a failure', () async {
    final bloc = _bloc(_FakeRepo());
    bloc.add(
      ExpenseCsvFileSelected(
        fileName: 'x.csv',
        bytes: utf8.encode('Date,Amount\n2024-01-01,10\n'),
      ),
    );
    final failure = await bloc.stream.firstWhere(
      (s) => s is ExpenseImportFailure,
    ) as ExpenseImportFailure;
    expect(failure.message, contains('Missing required column'));
    await bloc.close();
  });
}
