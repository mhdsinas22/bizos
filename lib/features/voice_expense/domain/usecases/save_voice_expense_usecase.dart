import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_entity.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:uuid/uuid.dart';

class SaveVoiceExpenseUseCase {
  final PersonalExpenseRepository repository;
  final Uuid uuid;

  SaveVoiceExpenseUseCase({required this.repository, Uuid? uuid})
    : uuid = uuid ?? const Uuid();

  Future<PersonalExpenseEntity> execute({
    required VoiceExpenseDraft draft,
    required String userId,
    required bool confirmed,
  }) async {
    if (!confirmed) {
      throw StateError(
        'Expense must be explicitly confirmed before saving.',
      );
    }

    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw SessionExpiredException(
        'Your session has expired. Please sign in to save this expense.',
      );
    }

    if (!draft.hasValidAmount) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    final requestedCategory = draft.matchedCategory?.trim() ?? '';
    if (requestedCategory.isEmpty) {
      throw ArgumentError('Please select a valid category before saving.');
    }

    // Re-validate the category against the owner's actual fetched categories.
    final fetchedCategories = await repository.getCategories(cleanUserId);
    final matchedEntity = fetchedCategories.where(
      (c) => c.name.trim().toLowerCase() == requestedCategory.toLowerCase(),
    );

    if (matchedEntity.isEmpty) {
      throw ArgumentError(
        'Category "$requestedCategory" was not found in your categories.',
      );
    }

    final canonicalCategory = matchedEntity.first.name;
    final sanitizedPayment = VoiceExpenseParser.sanitizePaymentMethod(
      draft.paymentMethod,
    );

    final idempotencyKey = draft.idempotencyKey.trim().isNotEmpty
        ? draft.idempotencyKey.trim()
        : 'voice:v1:${uuid.v4()}';

    final expense = PersonalExpenseEntity(
      id: uuid.v4(),
      ownerId: cleanUserId,
      amount: draft.amount!,
      category: canonicalCategory,
      paymentMethod: sanitizedPayment,
      description: draft.description.trim().isNotEmpty
          ? draft.description.trim()
          : canonicalCategory,
      expenseDate: draft.expenseDate,
      expenseTime: draft.expenseTime,
      idempotencyKey: idempotencyKey,
      createdAt: DateTime.now(),
    );

    await repository.addExpense(expense, cleanUserId);
    return expense;
  }
}
