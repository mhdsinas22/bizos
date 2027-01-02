import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/features/personal_life/presentation/widgets/personal_focus_task_tile.dart';
import 'package:bizos/features/task/data/models/task_model.dart';
import 'package:material_ui/material_ui.dart';

class PersonalTodaysFocusSection extends StatelessWidget {
  final List<TaskModel> focusTasks;
  final VoidCallback onViewAllTap;
  final ValueChanged<TaskModel> onToggleTask;
  final ValueChanged<TaskModel> onTaskTap;
  final VoidCallback onAddFirstTaskTap;

  const PersonalTodaysFocusSection({
    super.key,
    required this.focusTasks,
    required this.onViewAllTap,
    required this.onToggleTask,
    required this.onTaskTap,
    required this.onAddFirstTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Today's Focus",
                  style: TextStyle(
                    fontSize: 19.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                TextButton(
                  onPressed: onViewAllTap,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4F9D18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppTheme.primaryLightColor
                          : AppTheme.primaryLightColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : const Color(0xFFECF0F5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.045),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: focusTasks.isEmpty
                  ? InkWell(
                      onTap: onAddFirstTaskTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 26,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF56A618,
                                ).withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_task_rounded,
                                size: 19,
                                color: Color(0xFF56A618),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Set your focus for today',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tap + to add your top priority tasks',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < focusTasks.length; i++) ...[
                          PersonalFocusTaskTile(
                            task: focusTasks[i],
                            onToggle: () => onToggleTask(focusTasks[i]),
                            onTap: () => onTaskTap(focusTasks[i]),
                          ),
                          if (i < focusTasks.length - 1)
                            Divider(
                              height: 1,
                              thickness: 0.9,
                              indent: 56,
                              endIndent: 16,
                              color: isDark
                                  ? AppTheme.darkBorder
                                  : const Color(0xFFEEF2F6),
                            ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
