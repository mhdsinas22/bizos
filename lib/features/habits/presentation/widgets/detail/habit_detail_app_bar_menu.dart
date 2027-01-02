import 'package:material_ui/material_ui.dart';

class HabitDetailPopupMenu extends StatelessWidget {
  final VoidCallback onEditTap;
  final VoidCallback onLevelsTap;
  final VoidCallback onInsightsTap;
  final bool canDelete;
  final VoidCallback? onDeleteTap;

  const HabitDetailPopupMenu({
    super.key,
    required this.onEditTap,
    required this.onLevelsTap,
    required this.onInsightsTap,
    this.canDelete = false,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    const dangerRed = Color(0xFFEF4444);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, size: 21),
      onSelected: (value) {
        if (value == 'edit') {
          onEditTap();
        } else if (value == 'levels') {
          onLevelsTap();
        } else if (value == 'insights') {
          onInsightsTap();
        } else if (value == 'delete' && canDelete) {
          onDeleteTap?.call();
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 10),
              Text('Edit Habit'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'levels',
          child: Row(
            children: [
              Icon(Icons.military_tech_outlined, size: 18),
              SizedBox(width: 10),
              Text('Level Progression'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'insights',
          child: Row(
            children: [
              Icon(Icons.insights_rounded, size: 18),
              SizedBox(width: 10),
              Text('View Overall Insights'),
            ],
          ),
        ),
        if (canDelete) ...[
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, size: 18, color: dangerRed),
                SizedBox(width: 10),
                Text(
                  'Delete Habit',
                  style: TextStyle(
                    color: dangerRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
