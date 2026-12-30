import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_entity.dart';
import 'package:bizos/features/personal_expense/domain/repository/personal_expense_repository.dart';
import 'package:bizos/features/voice_expense/data/datasources/voice_expense_native_bridge.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/domain/services/voice_expense_parser.dart';
import 'package:bizos/features/voice_expense/domain/usecases/parse_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/domain/usecases/save_voice_expense_usecase.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_event.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class VoiceExpenseBloc extends Bloc<VoiceExpenseEvent, VoiceExpenseState> {
  final PersonalExpenseRepository repository;
  final ParseVoiceExpenseUseCase parseUseCase;
  final SaveVoiceExpenseUseCase saveUseCase;
  final VoiceExpenseNativeBridge? nativeBridge;
  final Uuid _uuid;

  String _activeUserId = '';
  String _currencyCode = 'INR';
  List<PersonalExpenseCategoryEntity> _cachedCategories = const [];
  final Map<String, PersonalExpenseEntity> _savedByIdempotencyKey = {};

  VoiceExpenseBloc({
    required this.repository,
    required this.parseUseCase,
    required this.saveUseCase,
    this.nativeBridge,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid(),
       super(const VoiceExpenseInitial()) {
    on<VoiceExpenseStarted>(_onStarted);
    on<VoiceListeningRequested>(_onListeningRequested);
    on<VoiceListeningStopped>(_onListeningStopped);
    on<VoiceUtteranceSubmitted>(_onUtteranceSubmitted);
    on<VoiceAmountSubmitted>(_onAmountSubmitted);
    on<VoiceCategorySelected>(_onCategorySelected);
    on<VoicePaymentMethodChanged>(_onPaymentMethodChanged);
    on<VoiceDateChanged>(_onDateChanged);
    on<VoiceExpenseConfirmed>(_onConfirmed);
    on<VoiceExpenseCancelled>(_onCancelled);
    on<VoiceExpenseReset>(_onReset);
  }

  Future<void> _onStarted(
    VoiceExpenseStarted event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    _activeUserId = event.userId.trim();
    _currencyCode = event.currencyCode.trim().isEmpty
        ? 'INR'
        : event.currencyCode.trim().toUpperCase();

    if (_activeUserId.isEmpty) {
      emit(
        const VoiceExpenseError(
          message:
              'Please sign in with an owner account to use Voice Expense Assistant.',
          isAuthError: true,
        ),
      );
      return;
    }

    emit(const VoiceExpenseLoadingCategories());

    try {
      _cachedCategories = await repository.getCategories(_activeUserId);

      final initial = event.initialUtterance?.trim();
      if (initial != null && initial.isNotEmpty) {
        await _processUtterance(initial, null, emit);
        return;
      }

      emit(
        VoiceExpenseReady(
          categories: _cachedCategories,
          promptMessage:
              'Tap the mic or type an expense like "Add 250 rupees petrol expense."',
        ),
      );
    } catch (e) {
      emit(_mapError(e));
    }
  }

  Future<void> _onListeningRequested(
    VoiceListeningRequested event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    if (_activeUserId.isEmpty) {
      emit(
        const VoiceExpenseError(
          message: 'Please sign in first to record an expense.',
          isAuthError: true,
        ),
      );
      return;
    }

    final currentDraft = _extractActiveDraft();
    emit(
      VoiceExpenseListening(
        categories: _cachedCategories,
        activeDraft: currentDraft,
      ),
    );

    if (nativeBridge == null) {
      emit(
        VoiceExpenseError(
          message: 'Voice recognition is unavailable on this device.',
          draft: currentDraft,
          categories: _cachedCategories,
        ),
      );
      return;
    }

    try {
      final spoken = await nativeBridge!.startListening();
      if (spoken == null || spoken.trim().isEmpty) {
        _restorePreviousOrReady(currentDraft, emit);
        return;
      }

      if (state is VoiceExpenseListening &&
          currentDraft != null &&
          currentDraft.isComplete) {
        // Check if user answered confirmation verbally while editing/listening
        if (_isAffirmative(spoken)) {
          await _saveDraft(currentDraft, emit);
          return;
        }
        if (_isNegative(spoken)) {
          emit(
            VoiceExpenseReady(
              categories: _cachedCategories,
              promptMessage: 'Expense cancelled. No entry was saved.',
              wasCancelled: true,
            ),
          );
          return;
        }
      }

      await _processUtterance(spoken, currentDraft, emit);
    } on PlatformException catch (e) {
      emit(
        VoiceExpenseError(
          message: e.message ?? 'Could not capture voice input.',
          draft: currentDraft,
          categories: _cachedCategories,
        ),
      );
    } catch (e) {
      emit(_mapError(e, draft: currentDraft));
    }
  }

  Future<void> _onListeningStopped(
    VoiceListeningStopped event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    await nativeBridge?.stopListening();
    if (state is VoiceExpenseListening) {
      _restorePreviousOrReady(_extractActiveDraft(), emit);
    }
  }

  Future<void> _onUtteranceSubmitted(
    VoiceUtteranceSubmitted event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final text = event.utterance.trim();
    if (text.isEmpty) return;

    if (_activeUserId.isEmpty) {
      emit(
        const VoiceExpenseError(
          message: 'Please sign in first to add an expense.',
          isAuthError: true,
        ),
      );
      return;
    }

    final currentState = state;
    if (currentState is VoiceExpenseAwaitingConfirmation) {
      if (_isAffirmative(text)) {
        await _saveDraft(currentState.draft, emit);
        return;
      }
      if (_isNegative(text)) {
        emit(
          VoiceExpenseReady(
            categories: _cachedCategories,
            promptMessage: 'Expense cancelled. Nothing was saved.',
            wasCancelled: true,
          ),
        );
        return;
      }
    }

    final activeDraft = _extractActiveDraft();
    try {
      await _processUtterance(text, activeDraft, emit);
    } catch (e) {
      emit(_mapError(e, draft: activeDraft));
    }
  }

  Future<void> _onAmountSubmitted(
    VoiceAmountSubmitted event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final activeDraft = _extractActiveDraft();
    if (event.amount <= 0 || !event.amount.isFinite) {
      final updated = (activeDraft ??
              VoiceExpenseDraft(
                idempotencyKey: 'voice:v1:${_uuid.v4()}',
                expenseDate: _today(),
                currencyCode: _currencyCode,
                availableCategories: _cachedCategories,
              ))
          .copyWith(
            clearAmount: true,
            hasInvalidAmount: true,
            invalidAmountReason: 'Amount must be greater than zero.',
          );
      _emitNextDraftState(updated, emit);
      return;
    }

    final base =
        activeDraft ??
        VoiceExpenseDraft(
          idempotencyKey: 'voice:v1:${_uuid.v4()}',
          expenseDate: _today(),
          currencyCode: _currencyCode,
          availableCategories: _cachedCategories,
        );

    final updated = base.copyWith(
      amount: event.amount,
      hasInvalidAmount: false,
      clearInvalidAmountReason: true,
    );
    _emitNextDraftState(updated, emit);
  }

  Future<void> _onCategorySelected(
    VoiceCategorySelected event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final cleanName = event.categoryName.trim();
    if (cleanName.isEmpty) return;

    final match = _cachedCategories.where(
      (c) => c.name.trim().toLowerCase() == cleanName.toLowerCase(),
    );
    if (match.isEmpty) {
      emit(
        VoiceExpenseError(
          message: 'Category "$cleanName" is not in your available categories.',
          draft: _extractActiveDraft(),
          categories: _cachedCategories,
        ),
      );
      return;
    }

    final canonicalName = match.first.name;
    final activeDraft = _extractActiveDraft();
    final base =
        activeDraft ??
        VoiceExpenseDraft(
          idempotencyKey: 'voice:v1:${_uuid.v4()}',
          expenseDate: _today(),
          currencyCode: _currencyCode,
          availableCategories: _cachedCategories,
        );

    final updated = base.copyWith(
      matchedCategory: canonicalName,
      categoryMatchStatus: CategoryMatchStatus.matched,
      ambiguousCategories: const [],
      description: base.description.trim().isEmpty
          ? canonicalName
          : base.description,
    );

    _emitNextDraftState(updated, emit);
  }

  Future<void> _onPaymentMethodChanged(
    VoicePaymentMethodChanged event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final activeDraft = _extractActiveDraft();
    if (activeDraft == null) return;

    final sanitized = VoiceExpenseParser.sanitizePaymentMethod(
      event.paymentMethod,
    );
    final updated = activeDraft.copyWith(
      paymentMethod: sanitized,
      isPaymentMethodExplicit: true,
    );
    _emitNextDraftState(updated, emit);
  }

  Future<void> _onDateChanged(
    VoiceDateChanged event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final activeDraft = _extractActiveDraft();
    if (activeDraft == null) return;

    final updated = activeDraft.copyWith(
      expenseDate: DateTime(
        event.expenseDate.year,
        event.expenseDate.month,
        event.expenseDate.day,
      ),
    );
    _emitNextDraftState(updated, emit);
  }

  Future<void> _onConfirmed(
    VoiceExpenseConfirmed event,
    Emitter<VoiceExpenseState> emit,
  ) async {
    if (state is VoiceExpenseSaving) return;

    final current = state;
    final VoiceExpenseDraft? draft;
    if (current is VoiceExpenseAwaitingConfirmation) {
      draft = current.draft;
    } else if (current is VoiceExpenseError &&
        current.draft != null &&
        current.draft!.isComplete) {
      draft = current.draft;
    } else {
      draft = null;
    }

    if (draft == null || !draft.isComplete) {
      emit(
        VoiceExpenseError(
          message: 'Please complete amount and category before saving.',
          draft: _extractActiveDraft(),
          categories: _cachedCategories,
        ),
      );
      return;
    }

    await _saveDraft(draft, emit);
  }

  void _onCancelled(
    VoiceExpenseCancelled event,
    Emitter<VoiceExpenseState> emit,
  ) {
    emit(
      VoiceExpenseReady(
        categories: _cachedCategories,
        promptMessage: 'Expense cancelled. Nothing was saved.',
        wasCancelled: true,
      ),
    );
  }

  void _onReset(VoiceExpenseReset event, Emitter<VoiceExpenseState> emit) {
    emit(
      VoiceExpenseReady(
        categories: _cachedCategories,
        promptMessage:
            'Tap the mic or type an expense like "Add 250 rupees petrol expense."',
      ),
    );
  }

  Future<void> _processUtterance(
    String utterance,
    VoiceExpenseDraft? existingDraft,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final draft = await parseUseCase.execute(
      utterance: utterance,
      userId: _activeUserId,
      existingDraft: existingDraft,
      currencyCode: _currencyCode,
    );
    _cachedCategories = draft.availableCategories;
    _emitNextDraftState(draft, emit);
  }

  void _emitNextDraftState(
    VoiceExpenseDraft draft,
    Emitter<VoiceExpenseState> emit,
  ) {
    if (draft.isComplete) {
      emit(
        VoiceExpenseAwaitingConfirmation(
          draft: draft,
          summaryMessage: draft.confirmationSummary(),
          categories: _cachedCategories,
        ),
      );
      return;
    }

    emit(
      VoiceExpenseNeedsFollowUp(
        draft: draft,
        followUpType: draft.nextFollowUp,
        promptMessage: draft.followUpPrompt(),
        categories: _cachedCategories,
      ),
    );
  }

  Future<void> _saveDraft(
    VoiceExpenseDraft draft,
    Emitter<VoiceExpenseState> emit,
  ) async {
    final alreadySaved = _savedByIdempotencyKey[draft.idempotencyKey];
    if (alreadySaved != null) {
      emit(
        VoiceExpenseSaved(
          savedExpense: alreadySaved,
          draft: draft,
          categories: _cachedCategories,
          wasDuplicate: true,
        ),
      );
      return;
    }

    emit(VoiceExpenseSaving(draft: draft, categories: _cachedCategories));

    try {
      final saved = await saveUseCase.execute(
        draft: draft,
        userId: _activeUserId,
        confirmed: true,
      );
      _savedByIdempotencyKey[draft.idempotencyKey] = saved;
      emit(
        VoiceExpenseSaved(
          savedExpense: saved,
          draft: draft,
          categories: _cachedCategories,
        ),
      );
    } catch (e) {
      emit(_mapError(e, draft: draft));
    }
  }

  void _restorePreviousOrReady(
    VoiceExpenseDraft? draft,
    Emitter<VoiceExpenseState> emit,
  ) {
    if (draft != null) {
      _emitNextDraftState(draft, emit);
    } else {
      emit(
        VoiceExpenseReady(
          categories: _cachedCategories,
          promptMessage:
              'Tap the mic or type an expense like "Add 250 rupees petrol expense."',
        ),
      );
    }
  }

  VoiceExpenseDraft? _extractActiveDraft() {
    final current = state;
    if (current is VoiceExpenseNeedsFollowUp) return current.draft;
    if (current is VoiceExpenseAwaitingConfirmation) return current.draft;
    if (current is VoiceExpenseListening) return current.activeDraft;
    if (current is VoiceExpenseError) return current.draft;
    return null;
  }

  VoiceExpenseError _mapError(Object error, {VoiceExpenseDraft? draft}) {
    if (error is SessionExpiredException || error is UserNotAuthorizedException) {
      return VoiceExpenseError(
        message: error.toString(),
        draft: draft,
        categories: _cachedCategories,
        isAuthError: true,
      );
    }
    if (error is ServerException) {
      final msg = error.message.toLowerCase();
      final isAuth =
          msg.contains('access denied') ||
          msg.contains('session') ||
          msg.contains('owner');
      return VoiceExpenseError(
        message: error.message,
        draft: draft,
        categories: _cachedCategories,
        isAuthError: isAuth,
      );
    }
    return VoiceExpenseError(
      message: error.toString().replaceFirst('Exception: ', ''),
      draft: draft,
      categories: _cachedCategories,
    );
  }

  bool _isAffirmative(String text) {
    final clean = text.trim().toLowerCase().replaceAll(RegExp(r'[.!?,]'), '');
    return const {
      'yes',
      'yeah',
      'yep',
      'yup',
      'ok',
      'okay',
      'sure',
      'confirm',
      'save',
      'save it',
      'yes save it',
      'go ahead',
      'proceed',
    }.contains(clean);
  }

  bool _isNegative(String text) {
    final clean = text.trim().toLowerCase().replaceAll(RegExp(r'[.!?,]'), '');
    return const {
      'no',
      'nope',
      'nah',
      'cancel',
      'stop',
      'reject',
      'dont save',
      "don't save",
      'discard',
    }.contains(clean);
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}
