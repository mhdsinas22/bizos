import 'package:material_ui/material_ui.dart';

class HabitFormFieldLabel extends StatelessWidget {
  final String label;
  final String? optionalText;

  const HabitFormFieldLabel(
    this.label, {
    super.key,
    this.optionalText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      color: isDark ? Colors.white : const Color(0xFF0F172A),
    );

    if (optionalText == null) {
      return Text(label, style: baseStyle);
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: optionalText,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
