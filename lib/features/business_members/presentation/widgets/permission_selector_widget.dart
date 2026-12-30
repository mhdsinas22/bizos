import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/business_members/domain/entities/business_permission_entity.dart';
import 'package:material_ui/material_ui.dart';

class PermissionSelectorWidget extends StatelessWidget {
  final String accessLevel; // 'full' or 'custom'
  final Set<String> selectedPermissions;
  final ValueChanged<String> onTogglePermission;
  final void Function(String moduleKey, List<String> keys, bool selectAll)
  onToggleGroup;

  const PermissionSelectorWidget({
    super.key,
    required this.accessLevel,
    required this.selectedPermissions,
    required this.onTogglePermission,
    required this.onToggleGroup,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFullAccess = accessLevel.toLowerCase() == 'full';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFullAccess)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.success.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.success,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Full Access is active — all ${BusinessPermissionCatalog.totalPermissionsCount} permissions across every business module are checked. Uncheck any item below to automatically switch to Custom Access.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ...BusinessPermissionCatalog.groups.map((group) {
          final groupKeys = group.permissionKeys;
          final selectedInGroup = isFullAccess
              ? groupKeys.length
              : groupKeys.where(selectedPermissions.contains).length;
          final allSelectedInGroup = selectedInGroup == groupKeys.length;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : Colors.black.withValues(alpha: 0.07),
              ),
            ),
            child: Column(
              children: [
                // Group Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.03)
                        : Colors.black.withValues(alpha: 0.02),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          group.icon,
                          size: 18,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$selectedInGroup / ${groupKeys.length} selected',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11.5,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        key: Key('group_toggle_${group.moduleKey}'),
                        onPressed: () {
                          onToggleGroup(
                            group.moduleKey,
                            groupKeys,
                            !allSelectedInGroup,
                          );
                        },
                        child: Text(
                          allSelectedInGroup ? 'Deselect All' : 'Select All',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Individual Permission Checkboxes
                ...group.permissions.map((perm) {
                  final isChecked =
                      isFullAccess || selectedPermissions.contains(perm.key);
                  return CheckboxListTile(
                    key: Key('perm_checkbox_${perm.key}'),
                    value: isChecked,
                    activeColor: AppTheme.primaryColor,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(
                      perm.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      perm.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                    onChanged: (_) => onTogglePermission(perm.key),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }
}
