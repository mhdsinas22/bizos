import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:material_ui/material_ui.dart';

class WholeBusinessScopeBanner extends StatelessWidget {
  final List<BusinessModel> allBusinesses;
  final List<BusinessModel> selectedBusinesses;
  final VoidCallback onSelectAllTap;
  final VoidCallback onOpenFilterTap;
  final VoidCallback onRefreshTap;

  const WholeBusinessScopeBanner({
    super.key,
    required this.allBusinesses,
    required this.selectedBusinesses,
    required this.onSelectAllTap,
    required this.onOpenFilterTap,
    required this.onRefreshTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAllSelected =
        allBusinesses.isNotEmpty &&
        selectedBusinesses.length == allBusinesses.length;

    final scopeTitle = isAllSelected
        ? 'Whole Business (${allBusinesses.length} Businesses)'
        : (selectedBusinesses.length == 1
              ? selectedBusinesses.first.name
              : '${selectedBusinesses.length} of ${allBusinesses.length} Businesses Combined');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111728) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF1E283D) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(
                    alpha: isDark ? 0.20 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.hub_rounded,
                      size: 15,
                      color: isDark
                          ? AppTheme.primaryLightColor
                          : AppTheme.primaryDarkColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isAllSelected ? 'WHOLE BUSINESS' : 'FILTERED PORTFOLIO',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                        color: isDark
                            ? AppTheme.primaryLightColor
                            : AppTheme.primaryDarkColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (!isAllSelected && allBusinesses.length > 1)
                TextButton(
                  onPressed: onSelectAllTap,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Select All',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                onPressed: onRefreshTap,
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 19,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
                tooltip: 'Refresh analytics',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scopeTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selectedBusinesses.map((b) => b.name).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: onOpenFilterTap,
                icon: const Icon(Icons.tune_rounded, size: 16),
                label: const Text('Filter'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
