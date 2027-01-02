import 'package:bizos/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class PersonalLeafBadgeIcon extends StatelessWidget {
  final double size;

  const PersonalLeafBadgeIcon({super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E3518), const Color(0xFF27471E)]
              : [const Color(0xFFEAF7DC), const Color(0xFFD9F0C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.58, size * 0.58),
          painter: const PersonalLeafPainter(),
        ),
      ),
    );
  }
}

class PersonalLeafPainter extends CustomPainter {
  const PersonalLeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leafPath = Path()
      ..moveTo(w * 0.16, h * 0.86)
      ..cubicTo(w * 0.12, h * 0.42, w * 0.42, h * 0.14, w * 0.88, h * 0.10)
      ..cubicTo(w * 0.88, h * 0.56, w * 0.58, h * 0.88, w * 0.16, h * 0.86)
      ..close();

    final leafPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7CCF35), Color(0xFF3E8E14)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(leafPath, leafPaint);

    // Subtle upper highlight half
    final upperHalfPath = Path()
      ..moveTo(w * 0.16, h * 0.86)
      ..cubicTo(w * 0.12, h * 0.42, w * 0.42, h * 0.14, w * 0.88, h * 0.10)
      ..quadraticBezierTo(w * 0.48, h * 0.48, w * 0.16, h * 0.86)
      ..close();

    final highlightPaint = Paint()
      ..color = const Color(0xFFB4F06E).withValues(alpha: 0.32);
    canvas.drawPath(upperHalfPath, highlightPaint);

    // Stem & central vein
    final veinPaint = Paint()
      ..color = const Color(0xFF2B6B0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;

    final veinPath = Path()
      ..moveTo(w * 0.10, h * 0.92)
      ..quadraticBezierTo(w * 0.45, h * 0.54, w * 0.74, h * 0.24);
    canvas.drawPath(veinPath, veinPaint);
  }

  @override
  bool shouldRepaint(covariant PersonalLeafPainter oldDelegate) => false;
}

class PersonalTasksBadgeIcon extends StatelessWidget {
  final double size;

  const PersonalTasksBadgeIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF69BF22),
            Color.lerp(primaryColor, AppTheme.primaryDarkColor, 0.35) ??
                Color(0xFF4B9912),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.27),
        boxShadow: [],
      ),
      child: Icon(Icons.check_rounded, color: Colors.white, size: size * 0.64),
    );
  }
}

class PersonalHabitsTargetIcon extends StatelessWidget {
  final double size;

  const PersonalHabitsTargetIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const PersonalHabitsTargetPainter()),
    );
  }
}

class PersonalHabitsTargetPainter extends CustomPainter {
  const PersonalHabitsTargetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final shadowPaint = Paint()
      ..color = const Color(0xFFEF4444).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center.translate(0, 2), radius * 0.9, shadowPaint);

    final outerRed = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFF6B57), Color(0xFFDC2626)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    final whiteRing = Paint()..color = Colors.white;

    canvas.drawCircle(center, radius * 0.94, outerRed);
    canvas.drawCircle(center, radius * 0.68, whiteRing);
    canvas.drawCircle(center, radius * 0.46, outerRed);
    canvas.drawCircle(center, radius * 0.22, whiteRing);
    canvas.drawCircle(center, radius * 0.11, outerRed);
  }

  @override
  bool shouldRepaint(covariant PersonalHabitsTargetPainter oldDelegate) =>
      false;
}

class PersonalWaterDropIcon extends StatelessWidget {
  final double size;

  const PersonalWaterDropIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const PersonalWaterDropPainter()),
    );
  }
}

class PersonalWaterDropPainter extends CustomPainter {
  const PersonalWaterDropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final dropPath = Path()
      ..moveTo(w * 0.5, h * 0.06)
      ..cubicTo(w * 0.58, h * 0.20, w * 0.84, h * 0.48, w * 0.84, h * 0.66)
      ..cubicTo(w * 0.84, h * 0.85, w * 0.69, h * 0.96, w * 0.5, h * 0.96)
      ..cubicTo(w * 0.31, h * 0.96, w * 0.16, h * 0.85, w * 0.16, h * 0.66)
      ..cubicTo(w * 0.16, h * 0.48, w * 0.42, h * 0.20, w * 0.5, h * 0.06)
      ..close();

    final shadowPaint = Paint()
      ..color = const Color(0xFF0EA5E9).withValues(alpha: 0.24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(dropPath, shadowPaint);
    canvas.restore();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7DD3FC), Color(0xFF29B6F6), Color(0xFF0284C7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(dropPath, fillPaint);

    // Glossy left highlight arc
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round;

    final shinePath = Path()
      ..moveTo(w * 0.34, h * 0.50)
      ..quadraticBezierTo(w * 0.27, h * 0.66, w * 0.36, h * 0.78);
    canvas.drawPath(shinePath, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant PersonalWaterDropPainter oldDelegate) => false;
}

class PersonalDiaryBookIcon extends StatelessWidget {
  final double size;

  const PersonalDiaryBookIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const PersonalDiaryBookPainter()),
    );
  }
}

class PersonalDiaryBookPainter extends CustomPainter {
  const PersonalDiaryBookPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leftPage = Path()
      ..moveTo(w * 0.50, h * 0.23)
      ..quadraticBezierTo(w * 0.28, h * 0.15, w * 0.08, h * 0.21)
      ..lineTo(w * 0.08, h * 0.79)
      ..quadraticBezierTo(w * 0.28, h * 0.73, w * 0.50, h * 0.83)
      ..close();

    final rightPage = Path()
      ..moveTo(w * 0.50, h * 0.23)
      ..quadraticBezierTo(w * 0.72, h * 0.15, w * 0.92, h * 0.21)
      ..lineTo(w * 0.92, h * 0.79)
      ..quadraticBezierTo(w * 0.72, h * 0.73, w * 0.50, h * 0.83)
      ..close();

    final leftFill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFD9F99D), Color(0xFFAEE856)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w * 0.5, h));

    final rightFill = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFCCF583), Color(0xFF9AD93D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.5, 0, w * 0.5, h));

    final borderPaint = Paint()
      ..color = const Color(0xFF56A618)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(leftPage, leftFill);
    canvas.drawPath(rightPage, rightFill);
    canvas.drawPath(leftPage, borderPaint);
    canvas.drawPath(rightPage, borderPaint);
  }

  @override
  bool shouldRepaint(covariant PersonalDiaryBookPainter oldDelegate) => false;
}

class PersonalTimeMarkClockIcon extends StatelessWidget {
  final double size;

  const PersonalTimeMarkClockIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const PersonalTimeMarkClockPainter()),
    );
  }
}

class PersonalTimeMarkClockPainter extends CustomPainter {
  const PersonalTimeMarkClockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    final faceFill = Paint()
      ..color = const Color(0xFF65B724).withValues(alpha: 0.10);
    canvas.drawCircle(center, radius, faceFill);

    final ringPaint = Paint()
      ..color = const Color(0xFF56A618)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085;
    canvas.drawCircle(center, radius, ringPaint);

    final handPaint = Paint()
      ..color = const Color(0xFF4C9B14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round;

    // Vertical minute hand & angled hour hand
    canvas.drawLine(
      center,
      Offset(center.dx, center.dy - radius * 0.54),
      handPaint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.42, center.dy + radius * 0.14),
      handPaint,
    );
  }

  @override
  bool shouldRepaint(covariant PersonalTimeMarkClockPainter oldDelegate) =>
      false;
}

class PersonalStreakFlameIcon extends StatelessWidget {
  final double size;

  const PersonalStreakFlameIcon({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const PersonalStreakFlamePainter()),
    );
  }
}

class PersonalStreakFlamePainter extends CustomPainter {
  const PersonalStreakFlamePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final outerFlame = Path()
      ..moveTo(w * 0.52, h * 0.06)
      ..cubicTo(w * 0.72, h * 0.24, w * 0.86, h * 0.46, w * 0.82, h * 0.68)
      ..cubicTo(w * 0.79, h * 0.86, w * 0.66, h * 0.96, w * 0.50, h * 0.96)
      ..cubicTo(w * 0.32, h * 0.96, w * 0.18, h * 0.84, w * 0.18, h * 0.66)
      ..cubicTo(w * 0.18, h * 0.50, w * 0.27, h * 0.36, w * 0.35, h * 0.28)
      ..cubicTo(w * 0.34, h * 0.38, w * 0.38, h * 0.43, w * 0.42, h * 0.42)
      ..cubicTo(w * 0.40, h * 0.27, w * 0.44, h * 0.15, w * 0.52, h * 0.06)
      ..close();

    final outerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFB020), Color(0xFFF97316), Color(0xFFEA580C)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(outerFlame, outerPaint);

    final innerFlame = Path()
      ..moveTo(w * 0.51, h * 0.44)
      ..cubicTo(w * 0.63, h * 0.54, w * 0.68, h * 0.66, w * 0.65, h * 0.79)
      ..cubicTo(w * 0.63, h * 0.89, w * 0.57, h * 0.94, w * 0.50, h * 0.94)
      ..cubicTo(w * 0.41, h * 0.94, w * 0.35, h * 0.86, w * 0.36, h * 0.76)
      ..cubicTo(w * 0.37, h * 0.64, w * 0.44, h * 0.54, w * 0.51, h * 0.44)
      ..close();

    final innerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFEF08A), Color(0xFFFACC15)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, h * 0.4, w, h * 0.6));

    canvas.drawPath(innerFlame, innerPaint);
  }

  @override
  bool shouldRepaint(covariant PersonalStreakFlamePainter oldDelegate) => false;
}
