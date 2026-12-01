import 'dart:math' as math;
import 'package:flutter/material.dart';

enum BrandIconMode {
  fullOpaque,
  foregroundOnly,
  backgroundOnly,
  monochrome,
}

/// Renders the original **Fruit Cutter: Dojo Slice** emblem using pure Canvas vectors.
///
/// Features a dark plum-wood dojo backdrop, a cleanly sliced juicy watermelon
/// separated diagonally, energetic juice droplets, and a sweeping golden-cyan
/// katana slash arc.
class FruitCutterIconPainter extends CustomPainter {
  final BrandIconMode mode;

  const FruitCutterIconPainter({this.mode = BrandIconMode.fullOpaque});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & size;

    if (mode == BrandIconMode.fullOpaque || mode == BrandIconMode.backgroundOnly) {
      _drawDojoBackground(canvas, rect, s);
      if (mode == BrandIconMode.backgroundOnly) return;
    }

    if (mode == BrandIconMode.monochrome) {
      _drawMonochromeMark(canvas, size, s);
      return;
    }

    // Scale inside safe zone for Android adaptive icons (inner ~66% safe circle)
    canvas.save();
    if (mode == BrandIconMode.foregroundOnly) {
      canvas.translate(size.width * 0.16, size.height * 0.16);
      canvas.scale(0.68);
    } else {
      canvas.translate(size.width * 0.08, size.height * 0.08);
      canvas.scale(0.84);
    }

    _drawSlicedWatermelon(canvas, s);
    _drawJuiceDroplets(canvas, s);
    _drawKatanaSlash(canvas, s);

    canvas.restore();
  }

  void _drawDojoBackground(Canvas canvas, Rect rect, double s) {
    final bgPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.0, -0.15),
        radius: 0.9,
        colors: [
          Color(0xFF3E1854),
          Color(0xFF1F0C2E),
          Color(0xFF11061A),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Subtle wooden plank lines & golden rim glow
    final plankPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = s * 0.008;
    for (int i = 1; i < 6; i++) {
      final x = (rect.width / 6.0) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, rect.height), plankPaint);
    }

    // Soft warm center aura behind fruit
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFF6D00).withValues(alpha: 0.28),
          const Color(0xFFFF1744).withValues(alpha: 0.10),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: rect.center, radius: s * 0.45));
    canvas.drawCircle(rect.center, s * 0.45, auraPaint);
  }

  void _drawSlicedWatermelon(Canvas canvas, double s) {
    final cx = s * 0.5;
    final cy = s * 0.5;
    final r = s * 0.34;
    const cutAngle = -math.pi / 4.2; // Diagonal slash top-right to bottom-left

    // Shadow behind halves
    void drawHalf(Offset offset, bool topHalf) {
      canvas.save();
      canvas.translate(cx + offset.dx, cy + offset.dy);
      canvas.rotate(cutAngle);

      final sweepStart = topHalf ? math.pi : 0.0;
      const sweepAngle = math.pi;

      // Drop shadow
      final shadowPath = Path()
        ..arcTo(Rect.fromCircle(center: Offset(0, s * 0.025), radius: r), sweepStart, sweepAngle, true)
        ..close();
      canvas.drawPath(
        shadowPath,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
      );

      // Dark green outer rind
      final outerPath = Path()
        ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r), sweepStart, sweepAngle, true)
        ..close();
      canvas.drawPath(
        outerPath,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF15803D), Color(0xFF22C55E)],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      );

      // Crisp pale rind rim
      final palePath = Path()
        ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r * 0.90), sweepStart, sweepAngle, true)
        ..close();
      canvas.drawPath(palePath, Paint()..color = const Color(0xFFD9F99D));

      // Rich ruby-crimson flesh
      final fleshPath = Path()
        ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r * 0.83), sweepStart, sweepAngle, true)
        ..close();
      canvas.drawPath(
        fleshPath,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xFFFF4D6D), Color(0xFFE11D48)],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r * 0.83)),
      );

      // Glossy highlight along cut edge
      canvas.drawLine(
        Offset(-r * 0.80, 0),
        Offset(r * 0.80, 0),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = s * 0.014
          ..strokeCap = StrokeCap.round,
      );

      // Seeds
      final seedPaint = Paint()..color = const Color(0xFF2B0912);
      final dir = topHalf ? -1.0 : 1.0;
      final seedPositions = [
        Offset(-r * 0.42, dir * r * 0.24),
        Offset(-r * 0.14, dir * r * 0.42),
        Offset(r * 0.18, dir * r * 0.40),
        Offset(r * 0.44, dir * r * 0.22),
      ];
      for (final sp in seedPositions) {
        canvas.save();
        canvas.translate(sp.dx, sp.dy);
        canvas.rotate(topHalf ? 0.25 : -0.25);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: s * 0.022, height: s * 0.038),
          seedPaint,
        );
        canvas.restore();
      }

      canvas.restore();
    }

    drawHalf(Offset(-s * 0.036, -s * 0.044), true);
    drawHalf(Offset(s * 0.042, s * 0.048), false);
  }

  void _drawJuiceDroplets(Canvas canvas, double s) {
    final drops = [
      (Offset(s * 0.22, s * 0.24), s * 0.032, const Color(0xFFFF3D5A)),
      (Offset(s * 0.16, s * 0.34), s * 0.020, const Color(0xFFFFB300)),
      (Offset(s * 0.78, s * 0.72), s * 0.034, const Color(0xFFFF3D5A)),
      (Offset(s * 0.84, s * 0.61), s * 0.022, const Color(0xFF22C55E)),
      (Offset(s * 0.32, s * 0.78), s * 0.024, const Color(0xFFFF4D6D)),
      (Offset(s * 0.68, s * 0.19), s * 0.025, const Color(0xFFFFD700)),
    ];

    for (final d in drops) {
      canvas.drawCircle(
        d.$1,
        d.$2,
        Paint()..color = d.$3.withValues(alpha: 0.92),
      );
      canvas.drawCircle(
        d.$1 - Offset(d.$2 * 0.28, d.$2 * 0.28),
        d.$2 * 0.32,
        Paint()..color = Colors.white.withValues(alpha: 0.7),
      );
    }
  }

  void _drawKatanaSlash(Canvas canvas, double s) {
    final slashPath = Path()
      ..moveTo(s * 0.08, s * 0.86)
      ..quadraticBezierTo(s * 0.48, s * 0.54, s * 0.92, s * 0.12);

    // Outer neon orange-gold glow
    canvas.drawPath(
      slashPath,
      Paint()
        ..color = const Color(0xFFFF6D00).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.085
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.025),
    );

    // Tapered razor blade arc
    final bladePoly = Path()
      ..moveTo(s * 0.08, s * 0.86)
      ..quadraticBezierTo(s * 0.45, s * 0.51, s * 0.92, s * 0.12)
      ..quadraticBezierTo(s * 0.52, s * 0.58, s * 0.08, s * 0.86)
      ..close();

    canvas.drawPath(
      bladePoly,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFFFB300), Color(0xFFFFFFFF), Color(0xFF00E5FF)],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );

    // Spark star burst at tip
    final tip = Offset(s * 0.86, s * 0.18);
    final sparkPaint = Paint()
      ..color = const Color(0xFFFFF59D)
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(tip - Offset(s * 0.06, 0), tip + Offset(s * 0.06, 0), sparkPaint);
    canvas.drawLine(tip - Offset(0, s * 0.06), tip + Offset(0, s * 0.06), sparkPaint);
  }

  void _drawMonochromeMark(Canvas canvas, Size size, double s) {
    canvas.save();
    canvas.translate(size.width * 0.18, size.height * 0.18);
    canvas.scale(0.64);
    final white = Paint()..color = Colors.white;
    final cx = s * 0.5;
    final cy = s * 0.5;
    final r = s * 0.34;
    const cutAngle = -math.pi / 4.2;

    for (final top in [true, false]) {
      canvas.save();
      final offset = top ? Offset(-s * 0.04, -s * 0.045) : Offset(s * 0.04, s * 0.045);
      canvas.translate(cx + offset.dx, cy + offset.dy);
      canvas.rotate(cutAngle);
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: r),
          top ? math.pi : 0.0,
          math.pi,
          true,
        )
        ..close();
      canvas.drawPath(path, white);
      canvas.restore();
    }

    final slashPath = Path()
      ..moveTo(s * 0.08, s * 0.86)
      ..quadraticBezierTo(s * 0.45, s * 0.51, s * 0.92, s * 0.12)
      ..quadraticBezierTo(s * 0.52, s * 0.58, s * 0.08, s * 0.86)
      ..close();
    canvas.drawPath(slashPath, white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FruitCutterIconPainter oldDelegate) =>
      oldDelegate.mode != mode;
}
