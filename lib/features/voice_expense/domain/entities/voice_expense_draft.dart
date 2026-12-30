import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

enum CategoryMatchStatus { matched, ambiguous, unmatched }

class CategoryMatchResult extends Equatable {
  final CategoryMatchStatus status;
  final PersonalExpenseCategoryEntity? matchedCategory;
  final List<PersonalExpenseCategoryEntity> candidates;

  const CategoryMatchResult({
    required this.status,
    this.matchedCategory,
    this.candidates = const [],
  });

  @override
  List<Object?> get props => [status, matchedCategory, candidates];
}

enum VoiceFollowUpType { none, amount, category, confirm }

class VoiceExpenseDraft extends Equatable {
  final String idempotencyKey;
  final String rawUtterance;
  final double? amount;
  final bool hasInvalidAmount;
  final String? invalidAmountReason;
  final String? categoryHint;
  final String? matchedCategory;
  final CategoryMatchStatus categoryMatchStatus;
  final List<PersonalExpenseCategoryEntity> ambiguousCategories;
  final List<PersonalExpenseCategoryEntity> availableCategories;
  final String paymentMethod;
  final bool isPaymentMethodExplicit;
  final String description;
  final DateTime expenseDate;
  final String? expenseTime;
  final String currencyCode;

  const VoiceExpenseDraft({
    required this.idempotencyKey,
    this.rawUtterance = '',
    this.amount,
    this.hasInvalidAmount = false,
    this.invalidAmountReason,
    this.categoryHint,
    this.matchedCategory,
    this.categoryMatchStatus = CategoryMatchStatus.unmatched,
    this.ambiguousCategories = const [],
    this.availableCategories = const [],
    this.paymentMethod = 'Cash',
    this.isPaymentMethodExplicit = false,
    this.description = '',
    required this.expenseDate,
    this.expenseTime,
    this.currencyCode = 'INR',
  });

  bool get hasValidAmount =>
      amount != null && amount! > 0 && amount!.isFinite && !hasInvalidAmount;

  bool get hasValidCategory =>
      matchedCategory != null && matchedCategory!.trim().isNotEmpty;

  bool get isComplete => hasValidAmount && hasValidCategory;

  VoiceFollowUpType get nextFollowUp {
    if (!hasValidAmount) return VoiceFollowUpType.amount;
    if (!hasValidCategory) return VoiceFollowUpType.category;
    return VoiceFollowUpType.confirm;
  }

  String followUpPrompt() {
    if (!hasValidAmount) {
      if (hasInvalidAmount && invalidAmountReason != null) {
        return '$invalidAmountReason How much did you spend?';
      }
      return 'How much did you spend?';
    }
    if (!hasValidCategory) {
      if (categoryMatchStatus == CategoryMatchStatus.ambiguous &&
          ambiguousCategories.isNotEmpty) {
        final names = ambiguousCategories.map((c) => c.name).join(', ');
        return 'Which category did you mean: $names?';
      }
      return 'Which category?';
    }
    return confirmationSummary();
  }

  String confirmationSummary({DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      expenseDate.year,
      expenseDate.month,
      expenseDate.day,
    );
    final dayDiff = today.difference(target).inDays;
    final String dateLabel;
    if (dayDiff == 0) {
      dateLabel = 'Today';
    } else if (dayDiff == 1) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('dd MMM yyyy').format(target);
    }

    final amountValue = amount ?? 0;
    final formattedAmount = amountValue == amountValue.roundToDouble()
        ? amountValue.toInt().toString()
        : amountValue.toStringAsFixed(2);
    final symbol = currencyCode.toUpperCase() == 'INR' ? '₹' : '$currencyCode ';

    final buffer = StringBuffer()
      ..writeln('I found the following expense:')
      ..writeln()
      ..writeln('Amount: $symbol$formattedAmount')
      ..writeln('Category: ${matchedCategory ?? 'Uncategorized'}')
      ..writeln('Payment: $paymentMethod')
      ..writeln('Date: $dateLabel');

    if (expenseTime != null && expenseTime!.trim().isNotEmpty) {
      buffer.writeln('Time: ${_formatDisplayTime(expenseTime!)}');
    }
    if (description.trim().isNotEmpty &&
        description.trim().toLowerCase() !=
            (matchedCategory ?? '').trim().toLowerCase()) {
      buffer.writeln('Note: ${description.trim()}');
    }

    buffer.writeln();
    buffer.write('Should I save this expense?');
    return buffer.toString();
  }

  static String _formatDisplayTime(String hhmmss) {
    final parts = hhmmss.split(':');
    if (parts.length < 2) return hhmmss;
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;
    final dt = DateTime(2000, 1, 1, hour, minute);
    return DateFormat('hh:mm a').format(dt);
  }

  VoiceExpenseDraft copyWith({
    String? idempotencyKey,
    String? rawUtterance,
    double? amount,
    bool clearAmount = false,
    bool? hasInvalidAmount,
    String? invalidAmountReason,
    bool clearInvalidAmountReason = false,
    String? categoryHint,
    bool clearCategoryHint = false,
    String? matchedCategory,
    bool clearMatchedCategory = false,
    CategoryMatchStatus? categoryMatchStatus,
    List<PersonalExpenseCategoryEntity>? ambiguousCategories,
    List<PersonalExpenseCategoryEntity>? availableCategories,
    String? paymentMethod,
    bool? isPaymentMethodExplicit,
    String? description,
    DateTime? expenseDate,
    String? expenseTime,
    bool clearExpenseTime = false,
    String? currencyCode,
  }) {
    return VoiceExpenseDraft(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      rawUtterance: rawUtterance ?? this.rawUtterance,
      amount: clearAmount ? null : (amount ?? this.amount),
      hasInvalidAmount: hasInvalidAmount ?? this.hasInvalidAmount,
      invalidAmountReason: clearInvalidAmountReason
          ? null
          : (invalidAmountReason ?? this.invalidAmountReason),
      categoryHint: clearCategoryHint
          ? null
          : (categoryHint ?? this.categoryHint),
      matchedCategory: clearMatchedCategory
          ? null
          : (matchedCategory ?? this.matchedCategory),
      categoryMatchStatus: categoryMatchStatus ?? this.categoryMatchStatus,
      ambiguousCategories: ambiguousCategories ?? this.ambiguousCategories,
      availableCategories: availableCategories ?? this.availableCategories,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaymentMethodExplicit:
          isPaymentMethodExplicit ?? this.isPaymentMethodExplicit,
      description: description ?? this.description,
      expenseDate: expenseDate ?? this.expenseDate,
      expenseTime: clearExpenseTime ? null : (expenseTime ?? this.expenseTime),
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idempotencyKey': idempotencyKey,
      'rawUtterance': rawUtterance,
      'amount': amount,
      'hasInvalidAmount': hasInvalidAmount,
      'invalidAmountReason': invalidAmountReason,
      'categoryHint': categoryHint,
      'matchedCategory': matchedCategory,
      'categoryMatchStatus': categoryMatchStatus.name,
      'ambiguousCategories': ambiguousCategories
          .map((c) => {'id': c.id, 'name': c.name})
          .toList(),
      'availableCategories': availableCategories
          .map((c) => {'id': c.id, 'name': c.name})
          .toList(),
      'paymentMethod': paymentMethod,
      'isPaymentMethodExplicit': isPaymentMethodExplicit,
      'description': description,
      'expenseDate': expenseDate.toIso8601String().split('T')[0],
      'expenseTime': expenseTime,
      'currencyCode': currencyCode,
      'nextFollowUp': nextFollowUp.name,
      'prompt': followUpPrompt(),
      'confirmationSummary': isComplete ? confirmationSummary() : null,
    };
  }

  @override
  List<Object?> get props => [
    idempotencyKey,
    rawUtterance,
    amount,
    hasInvalidAmount,
    invalidAmountReason,
    categoryHint,
    matchedCategory,
    categoryMatchStatus,
    ambiguousCategories,
    availableCategories,
    paymentMethod,
    isPaymentMethodExplicit,
    description,
    expenseDate,
    expenseTime,
    currencyCode,
  ];
}
