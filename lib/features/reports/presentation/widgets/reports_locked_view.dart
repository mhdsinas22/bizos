import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/subscription/presentation/widgets/premium_crown_illustration.dart';
import 'package:material_ui/material_ui.dart';

/// Displayed when a user on the Free plan attempts to access Reports or Business Reports.
/// Communicates the premium value proposition with an upgrade call-to-action.
class ReportsLockedView extends StatelessWidget {
  final VoidCallback onUpgradePressed;
  final VoidCallback? onComparePressed;

  const ReportsLockedView({
    super.key,
    required this.onUpgradePressed,
    this.onComparePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon with Crown and Lock badge
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF192A1D)
                          : const Color(0xFFECF7DC),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF28442D)
                            : const Color(0xFFD6EEBD),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF63B81E,
                          ).withValues(alpha: isDark ? 0.22 : 0.16),
                          blurRadius: 18,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const CrownBadgeIcon(
                      size: 34,
                      color: Color(0xFF5FB31D),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.3 : 0.08,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: Color(0xFFE11D48),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Eyebrow badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2F21)
                      : const Color(0xFFEAF5DC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2E4B32)
                        : const Color(0xFFD8EEBE),
                    width: 1,
                  ),
                ),
                child: Text(
                  'PREMIUM FEATURE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: isDark
                        ? AppTheme.primaryLightColor
                        : const Color(0xFF4A8B14),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                'Reports & Analytics is Locked',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: isDark
                      ? AppTheme.darkTextPrimary
                      : const Color(0xFF0F172A),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Generate in-depth business reports, P&L statements, export professional PDFs, and unlock executive intelligence with Haptic One Premium.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.45,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Feature perks card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkSurface
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? AppTheme.darkBorder
                        : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LockedFeatureRow(
                      label:
                          'Complete Business Analytics & Financial Statements',
                    ),
                    SizedBox(height: 10),
                    _LockedFeatureRow(
                      label: 'Export executive-ready PDF & Excel reports',
                    ),
                    SizedBox(height: 10),
                    _LockedFeatureRow(
                      label: 'Real-time Profit & Loss breakdown and trends',
                    ),
                    SizedBox(height: 10),
                    _LockedFeatureRow(
                      label: 'Reconciled income, expenses, and staff reports',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Primary Upgrade Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onUpgradePressed,
                  icon: const Icon(Icons.workspace_premium_rounded, size: 20),
                  label: const Text(
                    'Upgrade to Premium',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF63B81E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              if (onComparePressed != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: onComparePressed,
                  child: Text(
                    'Compare All Plans & Features',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LockedFeatureRow extends StatelessWidget {
  final String label;

  const _LockedFeatureRow({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: Color(0xFF63B81E),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.check_rounded, size: 11, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              height: 1.35,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : const Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}
