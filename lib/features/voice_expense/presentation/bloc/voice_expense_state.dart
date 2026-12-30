import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_entity.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:equatable/equatable.dart';

abstract class VoiceExpenseState extends Equatable {
  const VoiceExpenseState();

  @override
  List<Object?> get props => [];
}

class VoiceExpenseInitial extends VoiceExpenseState {
  const VoiceExpenseInitial();
}

class VoiceExpenseLoadingCategories extends VoiceExpenseState {
  const VoiceExpenseLoadingCategories();
}

class VoiceExpenseReady extends VoiceExpenseState {
  final List<PersonalExpenseCategoryEntity> categories;
  final String? promptMessage;
  final bool wasCancelled;

  const VoiceExpenseReady({
    required this.categories,
    this.promptMessage,
    this.wasCancelled = false,
  });

  @override
  List<Object?> get props => [categories, promptMessage, wasCancelled];
}

class VoiceExpenseListening extends VoiceExpenseState {
  final List<PersonalExpenseCategoryEntity> categories;
  final VoiceExpenseDraft? activeDraft;

  const VoiceExpenseListening({
    required this.categories,
    this.activeDraft,
  });

  @override
  List<Object?> get props => [categories, activeDraft];
}

class VoiceExpenseNeedsFollowUp extends VoiceExpenseState {
  final VoiceExpenseDraft draft;
  final VoiceFollowUpType followUpType;
  final String promptMessage;
  final List<PersonalExpenseCategoryEntity> categories;

  const VoiceExpenseNeedsFollowUp({
    required this.draft,
    required this.followUpType,
    required this.promptMessage,
    required this.categories,
  });

  @override
  List<Object?> get props => [draft, followUpType, promptMessage, categories];
}

class VoiceExpenseAwaitingConfirmation extends VoiceExpenseState {
  final VoiceExpenseDraft draft;
  final String summaryMessage;
  final List<PersonalExpenseCategoryEntity> categories;

  const VoiceExpenseAwaitingConfirmation({
    required this.draft,
    required this.summaryMessage,
    required this.categories,
  });

  @override
  List<Object?> get props => [draft, summaryMessage, categories];
}

class VoiceExpenseSaving extends VoiceExpenseState {
  final VoiceExpenseDraft draft;
  final List<PersonalExpenseCategoryEntity> categories;

  const VoiceExpenseSaving({
    required this.draft,
    required this.categories,
  });

  @override
  List<Object?> get props => [draft, categories];
}

class VoiceExpenseSaved extends VoiceExpenseState {
  final PersonalExpenseEntity savedExpense;
  final VoiceExpenseDraft draft;
  final List<PersonalExpenseCategoryEntity> categories;
  final bool wasDuplicate;

  const VoiceExpenseSaved({
    required this.savedExpense,
    required this.draft,
    required this.categories,
    this.wasDuplicate = false,
  });

  @override
  List<Object?> get props => [savedExpense, draft, categories, wasDuplicate];
}

class VoiceExpenseError extends VoiceExpenseState {
  final String message;
  final VoiceExpenseDraft? draft;
  final List<PersonalExpenseCategoryEntity> categories;
  final bool isAuthError;

  const VoiceExpenseError({
    required this.message,
    this.draft,
    this.categories = const [],
    this.isAuthError = false,
  });

  @override
  List<Object?> get props => [message, draft, categories, isAuthError];
}
