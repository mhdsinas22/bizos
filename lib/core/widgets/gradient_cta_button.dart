import 'package:material_ui/material_ui.dart';

/// Global reusable gradient call-to-action button supporting both full-width
/// primary buttons and compact header pill buttons.
class GradientCtaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final double height;
  final double borderRadius;
  final double fontSize;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final List<Color> gradientColors;
  final Color? shadowColor;

  const GradientCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 54,
    this.borderRadius = 28,
    this.fontSize = 16,
    this.iconSize = 22,
    this.padding,
    this.gradientColors = const [Color(0xFF34B82E), Color(0xFF1F931C)],
    this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveShadow = shadowColor ?? gradientColors.first;

    final button = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: effectiveShadow.withValues(alpha: 0.30),
            blurRadius: fullWidth ? 14 : 10,
            offset: Offset(0, fullWidth ? 5 : 3),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: padding,
          minimumSize: fullWidth ? null : Size.zero,
          tapTargetSize: fullWidth
              ? MaterialTapTargetSize.padded
              : MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : (icon != null
                  ? Icon(icon, size: iconSize)
                  : const SizedBox.shrink()),
        label: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );

    if (!fullWidth) return button;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: button,
    );
  }
}
