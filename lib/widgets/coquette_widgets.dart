import 'dart:math' as math;

import 'package:flutter/material.dart';

class CoquetteColors {
  static const background = Color(0xFFFFF5F9);
  static const primary = Color(0xFFFF7AAE);
  static const accent = Color(0xFFFF5C98);
  static const soft = Color(0xFFFFE1EC);
  static const border = Color(0xFFFFC6DC);
  static const text = Color(0xFF3A2630);
  static const muted = Color(0xFF8F6D7A);
}

class CoquetteScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final bool showDecorations;

  const CoquetteScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.bottomNavigationBar,
    this.showDecorations = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoquetteColors.background,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              backgroundColor: CoquetteColors.background,
              elevation: 0,
              actions: actions,
            ),
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          if (showDecorations) ...const [
            Positioned(
              top: 18,
              right: 20,
              child: CoquetteBow(size: 58, rotation: 0.16),
            ),
            Positioned(bottom: 28, left: 18, child: CoquetteDonut(size: 54)),
          ],
          body,
        ],
      ),
    );
  }
}

class CoquetteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const CoquetteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: CoquetteColors.border),
        boxShadow: [
          BoxShadow(
            color: CoquetteColors.primary.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class CoquetteBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const CoquetteBadge({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: CoquetteColors.soft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFB8D1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: CoquetteColors.accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8A4962),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class CoquetteBow extends StatelessWidget {
  final double size;
  final double rotation;

  const CoquetteBow({super.key, required this.size, required this.rotation});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: CustomPaint(size: Size(size, size * 0.58), painter: _BowPainter()),
    );
  }
}

class _BowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ribbonPaint = Paint()
      ..color = const Color(0xFFFF9AC3)
      ..style = PaintingStyle.fill;
    final shadowPaint = Paint()
      ..color = const Color(0xFFC94F7C).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final knotPaint = Paint()
      ..color = const Color(0xFFFF6FA7)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final leftWing = Path()
      ..moveTo(center.dx, center.dy)
      ..cubicTo(
        size.width * 0.18,
        -size.height * 0.06,
        -size.width * 0.04,
        size.height * 0.36,
        size.width * 0.08,
        size.height * 0.5,
      )
      ..cubicTo(
        -size.width * 0.04,
        size.height * 0.66,
        size.width * 0.18,
        size.height * 1.06,
        center.dx,
        center.dy,
      );
    final rightWing = Path()
      ..moveTo(center.dx, center.dy)
      ..cubicTo(
        size.width * 0.82,
        -size.height * 0.06,
        size.width * 1.04,
        size.height * 0.36,
        size.width * 0.92,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 1.04,
        size.height * 0.66,
        size.width * 0.82,
        size.height * 1.06,
        center.dx,
        center.dy,
      );

    canvas.drawPath(leftWing.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawPath(rightWing.shift(const Offset(0, 2)), shadowPaint);
    canvas.drawPath(leftWing, ribbonPaint);
    canvas.drawPath(rightWing, ribbonPaint);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.24,
        height: size.height * 0.44,
      ),
      knotPaint,
    );
    canvas.drawCircle(
      Offset(center.dx, center.dy - size.height * 0.04),
      size.width * 0.035,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CoquetteDonut extends StatelessWidget {
  final double size;

  const CoquetteDonut({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _DonutPainter());
  }
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final doughPaint = Paint()
      ..color = const Color(0xFFF6C085)
      ..style = PaintingStyle.fill;
    final icingPaint = Paint()
      ..color = const Color(0xFFFFB8D1)
      ..style = PaintingStyle.fill;
    final holePaint = Paint()
      ..color = CoquetteColors.background
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      center.translate(0, 3),
      radius,
      Paint()..color = const Color(0xFFC94F7C).withValues(alpha: 0.12),
    );
    canvas.drawCircle(center, radius, doughPaint);

    final icing = Path();
    for (var i = 0; i <= 32; i++) {
      final angle = (math.pi * 2 / 32) * i;
      final wave = math.sin(angle * 5) * radius * 0.06;
      final r = radius * 0.78 + wave;
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );

      if (i == 0) {
        icing.moveTo(point.dx, point.dy);
      } else {
        icing.lineTo(point.dx, point.dy);
      }
    }
    icing.close();

    canvas.drawPath(icing, icingPaint);
    canvas.drawCircle(center, radius * 0.32, holePaint);

    final sprinklePaints = [
      Paint()..color = CoquetteColors.accent,
      Paint()..color = Colors.white,
      Paint()..color = const Color(0xFF9ED8C3),
    ];

    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi * 0.21;
      final distance = radius * (0.46 + (i % 3) * 0.08);
      final point = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance,
      );
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 0.18,
            height: radius * 0.045,
          ),
          Radius.circular(radius * 0.04),
        ),
        sprinklePaints[i % sprinklePaints.length],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
