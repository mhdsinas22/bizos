import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/currency_formatter.dart';
import 'package:bizos/core/widgets/custom_button.dart';
import 'package:bizos/core/widgets/glass_card.dart';
import 'package:bizos/features/finance/presentation/widgets/payment_method_helper.dart';
import 'package:bizos/features/voice_expense/domain/entities/voice_expense_draft.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class VoiceExpenseConfirmationCard extends StatelessWidget {
  final VoiceExpenseDraft draft;
  final bool isSaving;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final ValueChanged<String> onPaymentMethodChanged;
  final ValueChanged<DateTime> onDateChanged;

  const VoiceExpenseConfirmationCard({
    super.key,
    required this.draft,
    required this.isSaving,
    required this.onConfirm,
    required this.onCancel,
    required this.onPaymentMethodChanged,
    required this.onDateChanged,
  });

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('dd MMM yyyy').format(target);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final amountText = CurrencyFormatter.format(draft.amount ?? 0);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color: AppTheme.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confirm Expense',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Review the extracted details before saving.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _DetailRow(
            label: 'Amount',
            value: amountText,
            highlight: true,
          ),
          const Divider(height: 20),
          _DetailRow(
            label: 'Category',
            value: draft.matchedCategory ?? '-',
          ),
          const Divider(height: 20),
          _DetailRow(
            label: 'Payment',
            value: draft.paymentMethod,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PaymentMethodHelper.allowedMethods.map((method) {
              final selected = draft.paymentMethod == method;
              return ChoiceChip(
                label: Text(method),
                selected: selected,
                onSelected: isSaving
                    ? null
                    : (_) => onPaymentMethodChanged(method),
                selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              );
            }).toList(),
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.lightTextSecondary,
                ),
              ),
              TextButton.icon(
                onPressed: isSaving
                    ? null
                    : () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: draft.expenseDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(const Duration(days: 1)),
                        );
                        if (picked != null) {
                          onDateChanged(picked);
                        }
                      },
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  _formatDateLabel(draft.expenseDate),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (draft.expenseTime != null && draft.expenseTime!.isNotEmpty) ...[
            const Divider(height: 16),
            _DetailRow(
              label: 'Time',
              value: draft.expenseTime!,
            ),
          ],
          if (draft.description.trim().isNotEmpty) ...[
            const Divider(height: 20),
            _DetailRow(
              label: 'Description',
              value: draft.description,
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Should I save this expense?',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving ? null : onCancel,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Save Expense',
                  icon: Icons.check_rounded,
                  isLoading: isSaving,
                  onPressed: isSaving ? null : onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: highlight
                ? theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                  )
                : theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ),
      ],
    );
  }
}
