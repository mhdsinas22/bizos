import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/core/widgets/custom_button.dart';
import 'package:bizos/core/widgets/glass_card.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/personal_expense/domain/entities/personal_expense_category_entity.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_bloc.dart';
import 'package:bizos/features/personal_expense/presentation/bloc/personal_expense_event.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_bloc.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_event.dart';
import 'package:bizos/features/voice_expense/presentation/bloc/voice_expense_state.dart';
import 'package:bizos/features/voice_expense/presentation/widgets/voice_expense_confirmation_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class VoiceExpenseAssistantPage extends StatefulWidget {
  final String? initialUtterance;
  final bool autoListenOnOpen;

  const VoiceExpenseAssistantPage({
    super.key,
    this.initialUtterance,
    this.autoListenOnOpen = false,
  });

  static Route<void> route({
    String? initialUtterance,
    bool autoListenOnOpen = false,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => VoiceExpenseAssistantPage(
        initialUtterance: initialUtterance,
        autoListenOnOpen: autoListenOnOpen,
      ),
    );
  }

  @override
  State<VoiceExpenseAssistantPage> createState() =>
      _VoiceExpenseAssistantPageState();
}

class _VoiceExpenseAssistantPageState extends State<VoiceExpenseAssistantPage> {
  final TextEditingController _inputController = TextEditingController();
  bool _triggeredInitialListen = false;

  static const List<String> _exampleUtterances = [
    'Add 250 rupees petrol expense',
    'Add 500 rupees food expense paid by UPI',
    'Yesterday I spent 1200 rupees on shopping',
    'Add 300 rupees for travelling by cash',
    'Today I spent 150 rupees on lunch',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      final userId = authState.user?.id ?? '';
      final currencyCode = authState.user?.currencyCode ?? 'INR';
      context.read<VoiceExpenseBloc>().add(
        VoiceExpenseStarted(
          userId: userId,
          initialUtterance: widget.initialUtterance,
          currencyCode: currencyCode,
        ),
      );
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _submitText() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    context.read<VoiceExpenseBloc>().add(VoiceUtteranceSubmitted(text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = context.read<AuthBloc>().state;
    final userId = authState.user?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Expense Assistant'),
        actions: [
          IconButton(
            tooltip: 'Siri & Voice Setup',
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => _showVoiceGuideSheet(context),
          ),
        ],
      ),
      body: BlocConsumer<VoiceExpenseBloc, VoiceExpenseState>(
        listener: (context, state) {
          if (state is VoiceExpenseReady &&
              widget.autoListenOnOpen &&
              !_triggeredInitialListen &&
              (widget.initialUtterance == null ||
                  widget.initialUtterance!.trim().isEmpty)) {
            _triggeredInitialListen = true;
            context.read<VoiceExpenseBloc>().add(
              const VoiceListeningRequested(),
            );
          }

          if (state is VoiceExpenseSaved) {
            if (userId.isNotEmpty) {
              context.read<PersonalExpenseBloc>().add(
                LoadPersonalExpenses(userId),
              );
            }
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildVoiceHero(context, state),
                        const SizedBox(height: 16),
                        _buildStateBody(context, state, isDark),
                      ],
                    ),
                  ),
                ),
                _buildInputBar(context, state, isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVoiceHero(BuildContext context, VoiceExpenseState state) {
    final theme = Theme.of(context);
    final isListening = state is VoiceExpenseListening;
    final isBusy =
        state is VoiceExpenseLoadingCategories || state is VoiceExpenseSaving;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GestureDetector(
            onTap: isBusy
                ? null
                : () {
                    final bloc = context.read<VoiceExpenseBloc>();
                    if (isListening) {
                      bloc.add(const VoiceListeningStopped());
                    } else {
                      bloc.add(const VoiceListeningRequested());
                    }
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isListening
                    ? AppTheme.error
                    : AppTheme.primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: (isListening
                            ? AppTheme.error
                            : AppTheme.primaryColor)
                        .withValues(alpha: 0.35),
                    blurRadius: isListening ? 22 : 12,
                    spreadRadius: isListening ? 4 : 0,
                  ),
                ],
              ),
              child: Icon(
                isListening ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isListening
                ? 'Listening... speak your expense'
                : 'Tap mic or type your expense',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            defaultTargetPlatform == TargetPlatform.iOS
                ? 'Works with Siri ("Hey Siri, add expense in Haptic One") & CarPlay Siri voice.'
                : 'Works with Android voice shortcuts & speech recognition.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStateBody(
    BuildContext context,
    VoiceExpenseState state,
    bool isDark,
  ) {
    final theme = Theme.of(context);

    if (state is VoiceExpenseLoadingCategories) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state is VoiceExpenseError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: AppTheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (state.draft != null && state.draft!.isComplete) ...[
            const SizedBox(height: 16),
            VoiceExpenseConfirmationCard(
              draft: state.draft!,
              isSaving: false,
              onConfirm: () => context.read<VoiceExpenseBloc>().add(
                const VoiceExpenseConfirmed(),
              ),
              onCancel: () => context.read<VoiceExpenseBloc>().add(
                const VoiceExpenseCancelled(),
              ),
              onPaymentMethodChanged: (m) => context
                  .read<VoiceExpenseBloc>()
                  .add(VoicePaymentMethodChanged(m)),
              onDateChanged: (d) =>
                  context.read<VoiceExpenseBloc>().add(VoiceDateChanged(d)),
            ),
          ] else if (state.draft != null) ...[
            const SizedBox(height: 16),
            _buildDraftProgressCard(context, state.draft!, isDark),
          ],
        ],
      );
    }

    if (state is VoiceExpenseNeedsFollowUp) {
      final candidateCategories =
          state.followUpType == VoiceFollowUpType.category
          ? (state.draft.categoryMatchStatus == CategoryMatchStatus.ambiguous &&
                    state.draft.ambiguousCategories.isNotEmpty
                ? state.draft.ambiguousCategories
                : state.categories)
          : const <PersonalExpenseCategoryEntity>[];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.promptMessage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.followUpType == VoiceFollowUpType.category &&
                    candidateCategories.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: candidateCategories.map((cat) {
                      return ActionChip(
                        label: Text(cat.name),
                        onPressed: () => context
                            .read<VoiceExpenseBloc>()
                            .add(VoiceCategorySelected(cat.name)),
                      );
                    }).toList(),
                  ),
                ],
                if (state.followUpType == VoiceFollowUpType.amount) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [100, 250, 500, 1000].map((amt) {
                      return ActionChip(
                        label: Text(
                          CurrencyFormatter.format(amt.toDouble()),
                        ),
                        onPressed: () => context
                            .read<VoiceExpenseBloc>()
                            .add(VoiceAmountSubmitted(amt.toDouble())),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildDraftProgressCard(context, state.draft, isDark),
        ],
      );
    }

    if (state is VoiceExpenseAwaitingConfirmation) {
      return VoiceExpenseConfirmationCard(
        draft: state.draft,
        isSaving: false,
        onConfirm: () => context.read<VoiceExpenseBloc>().add(
          const VoiceExpenseConfirmed(),
        ),
        onCancel: () => context.read<VoiceExpenseBloc>().add(
          const VoiceExpenseCancelled(),
        ),
        onPaymentMethodChanged: (m) => context
            .read<VoiceExpenseBloc>()
            .add(VoicePaymentMethodChanged(m)),
        onDateChanged: (d) =>
            context.read<VoiceExpenseBloc>().add(VoiceDateChanged(d)),
      );
    }

    if (state is VoiceExpenseSaving) {
      return VoiceExpenseConfirmationCard(
        draft: state.draft,
        isSaving: true,
        onConfirm: () {},
        onCancel: () {},
        onPaymentMethodChanged: (_) {},
        onDateChanged: (_) {},
      );
    }

    if (state is VoiceExpenseSaved) {
      return GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppTheme.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              state.wasDuplicate
                  ? 'Expense Already Saved'
                  : 'Expense Saved Successfully',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${CurrencyFormatter.format(state.savedExpense.amount)} • ${state.savedExpense.category} (${state.savedExpense.paymentMethod})',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Done'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Add Another',
                    icon: Icons.mic_rounded,
                    onPressed: () => context.read<VoiceExpenseBloc>().add(
                      const VoiceExpenseReset(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Ready / Listening / Initial state
    final promptMessage = state is VoiceExpenseReady
        ? state.promptMessage
        : null;
    final wasCancelled = state is VoiceExpenseReady && state.wasCancelled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (promptMessage != null)
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  wasCancelled
                      ? Icons.info_outline_rounded
                      : Icons.auto_awesome_rounded,
                  color: wasCancelled
                      ? AppTheme.warning
                      : AppTheme.primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    promptMessage,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Try saying or tapping an example',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _exampleUtterances.map((example) {
            return ActionChip(
              label: Text(example),
              onPressed: () => context.read<VoiceExpenseBloc>().add(
                VoiceUtteranceSubmitted(example),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDraftProgressCard(
    BuildContext context,
    VoiceExpenseDraft draft,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Extracted So Far',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => context.read<VoiceExpenseBloc>().add(
                  const VoiceExpenseCancelled(),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(
                  draft.hasValidAmount
                      ? 'Amount: ${CurrencyFormatter.format(draft.amount!)}'
                      : 'Amount: Needed',
                ),
              ),
              Chip(
                label: Text(
                  draft.hasValidCategory
                      ? 'Category: ${draft.matchedCategory}'
                      : 'Category: Needed',
                ),
              ),
              Chip(label: Text('Payment: ${draft.paymentMethod}')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(
    BuildContext context,
    VoiceExpenseState state,
    bool isDark,
  ) {
    final disabled =
        state is VoiceExpenseSaving || state is VoiceExpenseLoadingCategories;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              enabled: !disabled,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submitText(),
              decoration: InputDecoration(
                hintText: 'e.g. Add 250 rupees petrol expense',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            onPressed: disabled ? null : _submitText,
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }

  void _showVoiceGuideSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hands-Free & In-Car Voice Setup',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'iOS (Siri & Apple CarPlay):\n'
              '• Say "Hey Siri, add voice expense in Haptic One" or "Hey Siri, add expense in Haptic One".\n'
              '• Siri runs hands-free in CarPlay and asks follow-ups and confirmation before saving.\n'
              '• Dedicated CarPlay dashboard UI is restricted by Apple to approved categories (audio, navigation, charging, fueling, parking, food ordering, communication, driving tasks, or conversational AI).',
            ),
            const SizedBox(height: 12),
            const Text(
              'Android (Shortcuts & Android Auto):\n'
              '• Long-press the Haptic One app icon and pin the "Voice Expense" shortcut to launch directly into listening mode.\n'
              '• Dedicated Android Auto UI is restricted by Google Play to approved car app categories (Navigation, POI, IoT, Weather, Media, Messaging, Calling).',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Got It',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
