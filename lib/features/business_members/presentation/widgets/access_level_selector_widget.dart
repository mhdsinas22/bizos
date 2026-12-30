import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:material_ui/material_ui.dart';

class AccessLevelSelectorWidget extends StatelessWidget {
  final String accessLevel; // 'full' or 'custom'
  final int selectedPermissionCount;
  final VoidCallback onSelectFullAccess;
  final VoidCallback onSelectCustomAccess;

  const AccessLevelSelectorWidget({
    super.key,
    required this.accessLevel,
    required this.selectedPermissionCount,
    required this.onSelectFullAccess,
    required this.onSelectCustomAccess,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFull = accessLevel.toLowerCase() == 'full';
    final totalCount = BusinessPermissionCatalog.totalPermissionsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Access Level',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$selectedPermissionCount of $totalCount permissions enabled',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildAccessCard(
                context: context,
                key: const Key('full_access_card'),
                title: 'Full Access',
                subtitle:
                    'All $totalCount business permissions enabled across every module',
                icon: Icons.verified_user_rounded,
                isSelected: isFull,
                isDark: isDark,
                onTap: onSelectFullAccess,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAccessCard(
                context: context,
                key: const Key('custom_access_card'),
                title: 'Custom Access',
                subtitle:
                    'Choose specific modules and operations this member can access',
                icon: Icons.tune_rounded,
                isSelected: !isFull,
                isDark: isDark,
                onTap: onSelectCustomAccess,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccessCard({
    required BuildContext context,
    required Key key,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withValues(alpha: isDark ? 0.18 : 0.08)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.02)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : (isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.08)),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isSelected ? Colors.white : theme.iconTheme.color,
                  ),
                ),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected
                      ? AppTheme.primaryColor
                      : theme.disabledColor,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: isDark ? Colors.white70 : Colors.black54,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
