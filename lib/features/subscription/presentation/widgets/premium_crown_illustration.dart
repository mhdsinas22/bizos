import 'package:material_ui/material_ui.dart';

/// Custom vector crown icon matching the Haptic One Premium crown motif.
class CrownBadgeIcon extends StatelessWidget {
  final double size;
  final Color color;

  const CrownBadgeIcon({
    super.key,
    this.size = 22,
    this.color = const Color(0xFF63B81E),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CrownGlyphPainter(color: color),
    );
  }
}

class _CrownGlyphPainter extends CustomPainter {
  final Color color;

  const _CrownGlyphPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final crownPath = Path()
      ..moveTo(w * 0.16, h * 0.72)
      ..lineTo(w * 0.10, h * 0.34)
      ..lineTo(w * 0.33, h * 0.50)
      ..lineTo(w * 0.50, h * 0.24)
      ..lineTo(w * 0.67, h * 0.50)
      ..lineTo(w * 0.90, h * 0.34)
      ..lineTo(w * 0.84, h * 0.72)
      ..close();

    canvas.drawPath(crownPath, paint);

    // Base bar of crown
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.77, w * 0.68, h * 0.10),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(baseRect, paint);

    // Crown tip pearls
    final radius = w * 0.055;
    canvas.drawCircle(Offset(w * 0.10, h * 0.30), radius, paint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.20), radius * 1.1, paint);
    canvas.drawCircle(Offset(w * 0.90, h * 0.30), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _CrownGlyphPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// 3D-styled isometric lime crown on a two-tier pedestal with sparkles,
/// recreating the hero illustration from the reference designs.
class PremiumCrownIllustration extends StatelessWidget {
  final double size;

  const PremiumCrownIllustration({super.key, this.size = 118});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: size,
      height: size * 0.92,
      child: CustomPaint(painter: _PremiumCrownPedestalPainter(isDark: isDark)),
    );
  }
}

class _PremiumCrownPedestalPainter extends CustomPainter {
  final bool isDark;

  const _PremiumCrownPedestalPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft ambient radial glow behind the illustration
    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFB5E86C).withValues(alpha: isDark ? 0.22 : 0.32),
              const Color(0xFFEAF7D5).withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(w * 0.52, h * 0.54),
              radius: w * 0.48,
            ),
          );
    canvas.drawCircle(Offset(w * 0.52, h * 0.54), w * 0.48, glowPaint);

    // 1. Isometric square pedestal base
    final topFace = Path()
      ..moveTo(w * 0.50, h * 0.58)
      ..lineTo(w * 0.88, h * 0.71)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.12, h * 0.71)
      ..close();

    final leftFace = Path()
      ..moveTo(w * 0.12, h * 0.71)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.50, h * 0.96)
      ..lineTo(w * 0.12, h * 0.82)
      ..close();

    final rightFace = Path()
      ..moveTo(w * 0.88, h * 0.71)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.50, h * 0.96)
      ..lineTo(w * 0.88, h * 0.82)
      ..close();

    // Base shadow
    final shadowPath = Path()
      ..moveTo(w * 0.50, h * 0.64)
      ..lineTo(w * 0.91, h * 0.76)
      ..lineTo(w * 0.50, h * 0.99)
      ..lineTo(w * 0.09, h * 0.76)
      ..close();
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = const Color(
          0xFF569E16,
        ).withValues(alpha: isDark ? 0.25 : 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    canvas.drawPath(
      topFace,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF2B3E26), const Color(0xFF1F2F1B)]
              : [const Color(0xFFFFFFFF), const Color(0xFFEDF8DC)],
        ).createShader(Rect.fromLTWH(0, h * 0.58, w, h * 0.30)),
    );

    canvas.drawPath(
      leftFace,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF395929), const Color(0xFF518235)]
              : [const Color(0xFFE3F4C8), const Color(0xFFB5E375)],
        ).createShader(Rect.fromLTWH(w * 0.12, h * 0.71, w * 0.38, h * 0.25)),
    );

    canvas.drawPath(
      rightFace,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF62A333), const Color(0xFF3A641E)]
              : [const Color(0xFFA7DC5C), const Color(0xFFD9F0B8)],
        ).createShader(Rect.fromLTWH(w * 0.50, h * 0.71, w * 0.38, h * 0.25)),
    );

    // 2. Second tier oval cylinder platform
    final discHeight = h * 0.065;
    final ovalRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.65),
      width: w * 0.50,
      height: h * 0.14,
    );
    final lowerOvalRect = ovalRect.shift(Offset(0, discHeight));

    final cylinderPath = Path()
      ..moveTo(ovalRect.left, ovalRect.center.dy)
      ..lineTo(lowerOvalRect.left, lowerOvalRect.center.dy)
      ..arcTo(lowerOvalRect, 3.14159, -3.14159, false)
      ..lineTo(ovalRect.right, ovalRect.center.dy)
      ..close();

    canvas.drawPath(
      cylinderPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF8CD13D), Color(0xFFB8EA6B), Color(0xFF72BC25)],
        ).createShader(lowerOvalRect),
    );

    canvas.drawOval(
      ovalRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [const Color(0xFF38542A), const Color(0xFF283E1D)]
              : [const Color(0xFFFFFFFF), const Color(0xFFEAF7D4)],
        ).createShader(ovalRect),
    );

    // 3. Crown base ring
    final ringRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.56),
      width: w * 0.32,
      height: h * 0.08,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(ringRect, Radius.circular(w * 0.08)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF63B41C), Color(0xFF9EE04C), Color(0xFF5AA816)],
        ).createShader(ringRect),
    );

    // 4. 3D Crown body
    final crownBody = Path()
      ..moveTo(w * 0.34, h * 0.55)
      ..lineTo(w * 0.27, h * 0.29)
      ..lineTo(w * 0.41, h * 0.41)
      ..lineTo(w * 0.50, h * 0.20)
      ..lineTo(w * 0.59, h * 0.41)
      ..lineTo(w * 0.73, h * 0.29)
      ..lineTo(w * 0.66, h * 0.55)
      ..close();

    canvas.drawPath(
      crownBody,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Color(0xFFD6F88B),
            Color(0xFF9BE048),
            Color(0xFF67BC1E),
          ],
        ).createShader(Rect.fromLTWH(w * 0.27, h * 0.20, w * 0.46, h * 0.36)),
    );

    // Subtle crown highlight edge
    canvas.drawPath(
      crownBody,
      Paint()
        ..color = const Color(0xFF59A818).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 5. 3D spheres at crown tips
    _drawSphere(canvas, Offset(w * 0.27, h * 0.27), w * 0.036);
    _drawSphere(canvas, Offset(w * 0.50, h * 0.18), w * 0.042);
    _drawSphere(canvas, Offset(w * 0.73, h * 0.27), w * 0.036);

    // 6. Floating 4-point sparkles
    _drawSparkle(canvas, Offset(w * 0.24, h * 0.12), w * 0.055);
    _drawSparkle(canvas, Offset(w * 0.17, h * 0.26), w * 0.036);
    _drawSparkle(canvas, Offset(w * 0.83, h * 0.33), w * 0.044);
  }

  void _drawSphere(Canvas canvas, Offset center, double radius) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          radius: 0.9,
          colors: [Color(0xFFF2FFCB), Color(0xFFA4E550), Color(0xFF5BA916)],
        ).createShader(rect),
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF8CD638)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _PremiumCrownPedestalPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
