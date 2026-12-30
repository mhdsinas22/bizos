import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/dashboard/presentation/widgets/dashboard_profile_sheet.dart';
import 'package:bizos/features/dashboard/presentation/widgets/dashboard_settings_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Compact, properly aligned top header for the Subscription screen.
/// Displays optional back navigation, Haptic branding, role subtitle,
/// and Settings/Profile action buttons without overlapping hero content.
class SubscriptionHeader extends StatelessWidget {
  final UserModel? user;
  final String title;
  final String subtitle;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onProfileTap;
  final bool showBackIfCanPop;

  const SubscriptionHeader({
    super.key,
    this.user,
    this.title = 'Haptic One',
    this.subtitle = 'Owner Console',
    this.onSettingsTap,
    this.onProfileTap,
    this.showBackIfCanPop = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = showBackIfCanPop && Navigator.of(context).canPop();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkBg : const Color(0xFFF8FAFC),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppTheme.darkBorder.withValues(alpha: 0.6)
                : const Color(0xFFEFF3F8),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (canPop) ...[
            SubscriptionHeaderActionButton(
              icon: Icons.arrow_back_ios_new_rounded,
              tooltip: 'Back',
              iconSize: 16,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 10),
          ],
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.primaryColor.withValues(alpha: 0.20)
                  : const Color(0xFFEAF7D8),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.grid_view_rounded,
              size: 19,
              color: Color(0xFF5FB31D),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.15,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SubscriptionHeaderActionButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: onSettingsTap ?? () => DashboardSettingsSheet.show(context),
          ),
          const SizedBox(width: 8),
          SubscriptionHeaderActionButton(
            icon: Icons.person_outline_rounded,
            tooltip: 'Profile',
            onTap:
                onProfileTap ??
                () {
                  if (user != null) {
                    DashboardProfileSheet.show(context, user!);
                  }
                },
          ),
        ],
      ),
    );
  }
}

/// Circular icon button used in the SubscriptionHeader.
class SubscriptionHeaderActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double iconSize;

  const SubscriptionHeaderActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? const Color(0xFF161F30) : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: iconSize,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }
}
