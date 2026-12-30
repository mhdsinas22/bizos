import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/domain/services/category_matcher.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:uuid/uuid.dart';

class ParseVoiceExpenseUseCase {
  final PersonalExpenseRepository repository;
  final VoiceExpenseParser parser;
  final CategoryMatcher categoryMatcher;
  final Uuid uuid;

  ParseVoiceExpenseUseCase({
    required this.repository,
    VoiceExpenseParser? parser,
    CategoryMatcher? categoryMatcher,
    Uuid? uuid,
  }) : parser = parser ?? VoiceExpenseParser(),
       categoryMatcher = categoryMatcher ?? CategoryMatcher(),
       uuid = uuid ?? const Uuid();

  Future<VoiceExpenseDraft> execute({
    required String utterance,
    required String userId,
    VoiceExpenseDraft? existingDraft,
    String currencyCode = 'INR',
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw SessionExpiredException(
        'Please sign in to your Haptic One owner account to add expenses.',
      );
    }

    final categories = await repository.getCategories(cleanUserId);
    final parsed = parser.parse(utterance);

    if (existingDraft == null) {
      return _buildFreshDraft(
        parsed: parsed,
        categories: categories,
        currencyCode: currencyCode,
      );
    }

    return _mergeIntoExistingDraft(
      existingDraft: existingDraft,
      parsed: parsed,
      categories: categories,
      currencyCode: currencyCode,
    );
  }

  VoiceExpenseDraft _buildFreshDraft({
    required ParsedVoiceExpense parsed,
    required List<PersonalExpenseCategoryEntity> categories,
    required String currencyCode,
  }) {
    final matchResult = categoryMatcher.match(
      spokenText: parsed.categoryHint,
      categories: categories,
    );

    final matchedName = matchResult.status == CategoryMatchStatus.matched
        ? matchResult.matchedCategory?.name
        : null;

    final description = parsed.description.trim().isNotEmpty
        ? parsed.description.trim()
        : (matchedName ?? '');

    return VoiceExpenseDraft(
      idempotencyKey: 'voice:v1:${uuid.v4()}',
      rawUtterance: parsed.rawUtterance,
      amount: parsed.amount,
      hasInvalidAmount: parsed.hasInvalidAmount,
      invalidAmountReason: parsed.invalidAmountReason,
      categoryHint: parsed.categoryHint,
      matchedCategory: matchedName,
      categoryMatchStatus: matchResult.status,
      ambiguousCategories: matchResult.status == CategoryMatchStatus.ambiguous
          ? matchResult.candidates
          : const [],
      availableCategories: categories,
      paymentMethod: parsed.paymentMethod,
      isPaymentMethodExplicit: parsed.isPaymentMethodExplicit,
      description: description,
      expenseDate: parsed.expenseDate,
      expenseTime: parsed.expenseTime,
      currencyCode: currencyCode,
    );
  }

  VoiceExpenseDraft _mergeIntoExistingDraft({
    required VoiceExpenseDraft existingDraft,
    required ParsedVoiceExpense parsed,
    required List<PersonalExpenseCategoryEntity> categories,
    required String currencyCode,
  }) {
    double? nextAmount = existingDraft.amount;
    bool hasInvalidAmount = false;
    String? invalidAmountReason;

    if (parsed.hasInvalidAmount) {
      nextAmount = null;
      hasInvalidAmount = true;
      invalidAmountReason = parsed.invalidAmountReason;
    } else if (parsed.amount != null) {
      nextAmount = parsed.amount;
    }

    String? matchedCategory = existingDraft.matchedCategory;
    CategoryMatchStatus matchStatus = existingDraft.categoryMatchStatus;
    List<PersonalExpenseCategoryEntity> ambiguous =
        existingDraft.ambiguousCategories;
    String? categoryHint = existingDraft.categoryHint;

    if (parsed.categoryHint != null && parsed.categoryHint!.isNotEmpty) {
      final candidateCategories =
          existingDraft.categoryMatchStatus == CategoryMatchStatus.ambiguous &&
              existingDraft.ambiguousCategories.isNotEmpty
          ? existingDraft.ambiguousCategories
          : categories;

      final matchResult = categoryMatcher.match(
        spokenText: parsed.categoryHint,
        categories: candidateCategories,
      );

      // If restricting to ambiguous candidates didn't match, try all fetched categories
      final effectiveResult =
          matchResult.status == CategoryMatchStatus.unmatched &&
              candidateCategories != categories
          ? categoryMatcher.match(
              spokenText: parsed.categoryHint,
              categories: categories,
            )
          : matchResult;

      categoryHint = parsed.categoryHint;
      matchStatus = effectiveResult.status;
      if (effectiveResult.status == CategoryMatchStatus.matched) {
        matchedCategory = effectiveResult.matchedCategory?.name;
        ambiguous = const [];
      } else if (effectiveResult.status == CategoryMatchStatus.ambiguous) {
        matchedCategory = null;
        ambiguous = effectiveResult.candidates;
      } else if (!existingDraft.hasValidCategory) {
        matchedCategory = null;
        ambiguous = const [];
      }
    }

    final paymentMethod = parsed.isPaymentMethodExplicit
        ? parsed.paymentMethod
        : existingDraft.paymentMethod;
    final isPaymentMethodExplicit =
        parsed.isPaymentMethodExplicit || existingDraft.isPaymentMethodExplicit;

    final expenseDate = parsed.isDateExplicit
        ? parsed.expenseDate
        : existingDraft.expenseDate;
    final expenseTime = parsed.expenseTime ?? existingDraft.expenseTime;

    final description = existingDraft.description.trim().isNotEmpty
        ? existingDraft.description
        : (parsed.description.trim().isNotEmpty
              ? parsed.description.trim()
              : (matchedCategory ?? ''));

    final combinedUtterance = existingDraft.rawUtterance.isEmpty
        ? parsed.rawUtterance
        : '${existingDraft.rawUtterance} | ${parsed.rawUtterance}';

    return existingDraft.copyWith(
      rawUtterance: combinedUtterance,
      amount: nextAmount,
      clearAmount: nextAmount == null,
      hasInvalidAmount: hasInvalidAmount,
      invalidAmountReason: invalidAmountReason,
      clearInvalidAmountReason: invalidAmountReason == null,
      categoryHint: categoryHint,
      matchedCategory: matchedCategory,
      clearMatchedCategory: matchedCategory == null,
      categoryMatchStatus: matchStatus,
      ambiguousCategories: ambiguous,
      availableCategories: categories,
      paymentMethod: paymentMethod,
      isPaymentMethodExplicit: isPaymentMethodExplicit,
      description: description,
      expenseDate: expenseDate,
      expenseTime: expenseTime,
      currencyCode: currencyCode,
    );
  }
}
