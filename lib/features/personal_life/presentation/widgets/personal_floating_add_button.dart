import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class PersonalFloatingAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const PersonalFloatingAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF69BF22),
            Color.lerp(primaryColor, AppTheme.primaryDarkColor, 0.35) ??
                const Color(0xFF4B9912),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: const Center(
            child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
