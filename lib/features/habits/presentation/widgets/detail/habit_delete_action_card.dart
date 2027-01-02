import 'package:bizos/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

class HabitDeleteActionCard extends StatelessWidget {
  final bool isDeleting;
  final VoidCallback onTap;

  const HabitDeleteActionCard({
    super.key,
    required this.isDeleting,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const dangerRed = Color(0xFFEF4444);

    return AppSurfaceCard(
      borderRadius: 20,
      showShadow: false,
      backgroundColor: isDark
          ? dangerRed.withValues(alpha: 0.10)
          : const Color(0xFFFEF2F2),
      borderColor: dangerRed.withValues(alpha: isDark ? 0.35 : 0.28),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: isDeleting ? null : onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: dangerRed.withValues(alpha: isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: isDeleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: dangerRed,
                    ),
                  )
                : const Icon(
                    Icons.delete_outline_rounded,
                    color: dangerRed,
                    size: 22,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delete Habit',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: dangerRed,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Available at Level 1 (Starter · under 300 XP)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFFB91C1C),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: dangerRed,
          ),
        ],
      ),
    );
  }
}
