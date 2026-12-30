import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class PersonalDashboardCustomizeSheet extends StatefulWidget {
  final int initialWaterGoalMl;
  final int initialFocusLimit;
  final void Function(int waterGoalMl, int focusLimit) onSave;

  const PersonalDashboardCustomizeSheet({
    super.key,
    required this.initialWaterGoalMl,
    required this.initialFocusLimit,
    required this.onSave,
  });

  @override
  State<PersonalDashboardCustomizeSheet> createState() =>
      PersonalDashboardCustomizeSheetState();
}

class PersonalDashboardCustomizeSheetState
    extends State<PersonalDashboardCustomizeSheet> {
  late int _waterGoalMl;
  late int _focusLimit;

  static const List<int> waterPresetsMl = [1500, 2000, 2500, 3000, 3500];
  static const List<int> focusLimits = [3, 4, 5, 7];

  @override
  void initState() {
    super.initState();
    _waterGoalMl = widget.initialWaterGoalMl;
    _focusLimit = widget.initialFocusLimit;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Personal Preferences',
                style: TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Daily Water Goal',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: waterPresetsMl.map((goal) {
              final selected = _waterGoalMl == goal;
              final liters = (goal / 1000).toStringAsFixed(1);
              return ChoiceChip(
                label: Text('$liters L'),
                selected: selected,
                selectedColor: const Color(0xFF56A618).withValues(alpha: 0.18),
                labelStyle: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF4B9912)
                      : (isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
                onSelected: (_) {
                  setState(() => _waterGoalMl = goal);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            "Today's Focus Task Count",
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: focusLimits.map((count) {
              final selected = _focusLimit == count;
              return ChoiceChip(
                label: Text('Top $count Tasks'),
                selected: selected,
                selectedColor: const Color(0xFF56A618).withValues(alpha: 0.18),
                labelStyle: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF4B9912)
                      : (isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
                onSelected: (_) {
                  setState(() => _focusLimit = count);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                widget.onSave(_waterGoalMl, _focusLimit);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF56A618),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Save Preferences',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
