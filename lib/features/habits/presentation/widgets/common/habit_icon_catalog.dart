import 'package:material_ui/material_ui.dart';

class HabitIconSpec {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  final Color lightBg;
  final String colorHex;

  const HabitIconSpec({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.lightBg,
    required this.colorHex,
  });
}

class HabitIconCatalog {
  const HabitIconCatalog._();

  static const List<HabitIconSpec> primaryIcons = [
    HabitIconSpec(
      key: 'book',
      label: 'Reading',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF28A726),
      lightBg: Color(0xFFE9F8E8),
      colorHex: '#28A726',
    ),
    HabitIconSpec(
      key: 'fitness',
      label: 'Workout',
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF2EB82E),
      lightBg: Color(0xFFE9F8E8),
      colorHex: '#2EB82E',
    ),
    HabitIconSpec(
      key: 'water',
      label: 'Hydration',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF1898F0),
      lightBg: Color(0xFFE6F4FE),
      colorHex: '#1898F0',
    ),
    HabitIconSpec(
      key: 'nutrition',
      label: 'Healthy Diet',
      icon: Icons.apple_rounded,
      color: Color(0xFFEF4444),
      lightBg: Color(0xFFFEECEC),
      colorHex: '#EF4444',
    ),
    HabitIconSpec(
      key: 'sleep',
      label: 'Sleep & Rest',
      icon: Icons.nightlight_round,
      color: Color(0xFF8B5CF6),
      lightBg: Color(0xFFF2ECFE),
      colorHex: '#8B5CF6',
    ),
  ];

  static const List<HabitIconSpec> extraIcons = [
    HabitIconSpec(
      key: 'prayer',
      label: 'Mindfulness',
      icon: Icons.self_improvement_rounded,
      color: Color(0xFF0D9488),
      lightBg: Color(0xFFE6F9F6),
      colorHex: '#0D9488',
    ),
    HabitIconSpec(
      key: 'run',
      label: 'Running',
      icon: Icons.directions_run_rounded,
      color: Color(0xFFF97316),
      lightBg: Color(0xFFFFF1E6),
      colorHex: '#F97316',
    ),
    HabitIconSpec(
      key: 'focus',
      label: 'Deep Work',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEAB308),
      lightBg: Color(0xFFFEF9E6),
      colorHex: '#EAB308',
    ),
    HabitIconSpec(
      key: 'journal',
      label: 'Journaling',
      icon: Icons.edit_note_rounded,
      color: Color(0xFF6366F1),
      lightBg: Color(0xFFEEF0FE),
      colorHex: '#6366F1',
    ),
    HabitIconSpec(
      key: 'sunrise',
      label: 'Early Rise',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFFF59E0B),
      lightBg: Color(0xFFFEF5E6),
      colorHex: '#F59E0B',
    ),
    HabitIconSpec(
      key: 'finance',
      label: 'Savings',
      icon: Icons.savings_rounded,
      color: Color(0xFF16A34A),
      lightBg: Color(0xFFE8F8EE),
      colorHex: '#16A34A',
    ),
    HabitIconSpec(
      key: 'language',
      label: 'Learning',
      icon: Icons.school_rounded,
      color: Color(0xFFEC4899),
      lightBg: Color(0xFFFDEBF4),
      colorHex: '#EC4899',
    ),
  ];

  static List<HabitIconSpec> get allIcons => [...primaryIcons, ...extraIcons];

  static HabitIconSpec resolve(String? key) {
    final normalized = (key ?? 'book').trim().toLowerCase();
    for (final item in allIcons) {
      if (item.key == normalized) return item;
    }
    return primaryIcons.first;
  }
}

class HabitIconBadge extends StatelessWidget {
  final String iconKey;
  final double size;
  final double iconSize;
  final double borderRadius;

  const HabitIconBadge({
    super.key,
    required this.iconKey,
    this.size = 48,
    this.iconSize = 25,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spec = HabitIconCatalog.resolve(iconKey);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? spec.color.withValues(alpha: 0.18) : spec.lightBg,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: Icon(spec.icon, size: iconSize, color: spec.color),
    );
  }
}
