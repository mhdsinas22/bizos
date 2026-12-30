import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the plan price, billing period label (e.g., "/ month"),
/// and supporting billing caption (e.g., "Billed every month").
class PlanPriceSection extends StatelessWidget {
  final String priceText;
  final String periodLabel;
  final String billingCaption;

  const PlanPriceSection({
    super.key,
    required this.priceText,
    required this.periodLabel,
    required this.billingCaption,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 6,
          runSpacing: 2,
          children: [
            Text(
              priceText,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 1.0,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                periodLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
        if (billingCaption.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            billingCaption,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              height: 1.35,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
        ],
      ],
    );
  }
}
