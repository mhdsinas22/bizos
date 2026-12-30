import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bizos/features/business/data/models/business_model.dart';

class BusinessHeader extends StatelessWidget {
  final BusinessModel business;
  final VoidCallback onBack;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onSwitchBusinessTap;
  final String? roleBadgeLabel;
  final List<PopupMenuEntry<String>> Function(BuildContext)? menuItemsBuilder;
  final void Function(String)? onMenuItemSelected;

  const BusinessHeader({
    super.key,
    required this.business,
    required this.onBack,
    this.onSettingsTap,
    this.onSwitchBusinessTap,
    this.roleBadgeLabel,
    this.menuItemsBuilder,
    this.onMenuItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final initial = business.name.trim().isNotEmpty
        ? business.name.trim()[0].toUpperCase()
        : 'B';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          // Back button
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Business Avatar / Logo Squircle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.primaryDarkColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Business Name, Type, Role Badge, and Business Switcher trigger
          Expanded(
            child: InkWell(
              onTap: onSwitchBusinessTap,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Hero(
                            tag: 'biz-${business.id}',
                            child: Material(
                              type: MaterialType.transparency,
                              child: Text(
                                business.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  letterSpacing: -0.3,
                                  color: theme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        if (onSwitchBusinessTap != null) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            business.type.isNotEmpty
                                ? business.type
                                : 'General Business',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF133827)
                                : const Color(0xFFE6F7ED),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            roleBadgeLabel ?? 'Active',
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF059669),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Action: Switch Business
          if (onSwitchBusinessTap != null) ...[
            IconButton(
              icon: Icon(
                Icons.swap_horiz_rounded,
                size: 20,
                color: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
              ),
              tooltip: 'Switch Business',
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(38, 38),
                padding: EdgeInsets.zero,
              ),
              onPressed: onSwitchBusinessTap,
            ),
            const SizedBox(width: 6),
          ],

          // Action: Settings
          if (onSettingsTap != null)
            IconButton(
              icon: Icon(
                Icons.settings_outlined,
                size: 20,
                color: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
              ),
              tooltip: 'Settings',
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(38, 38),
                padding: EdgeInsets.zero,
              ),
              onPressed: onSettingsTap,
            ),

          // Action: More Menu
          if (menuItemsBuilder != null) ...[
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF475569),
              ),
              tooltip: 'More options',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(38, 38),
                padding: EdgeInsets.zero,
              ),
              itemBuilder: menuItemsBuilder!,
              onSelected: onMenuItemSelected,
            ),
          ],
        ],
      ),
    );
  }
}
