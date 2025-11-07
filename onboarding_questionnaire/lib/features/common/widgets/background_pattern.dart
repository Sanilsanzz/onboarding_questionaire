import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:onboarding_questionnaire/constants/colors/colors.dart';

/// Custom painter for angled wavy background pattern
class WavyPatternPainter extends CustomPainter {
  final Color patternColor;
  final double lineWidth;
  final double spacing;
  final double amplitude;
  final double wavelength;

  /// Angle of the lines relative to the +X axis (screen right). 
  final double angleDegrees;

  const WavyPatternPainter({
    this.patternColor = Colours.surfaceWhite1,
    this.lineWidth = 2.0,
    this.spacing = 35.0,
    this.amplitude = 6.0,
    this.wavelength = 30.0,
    this.angleDegrees = 45.0, 
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = patternColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Direction unit vector for the line at angle θ (y-axis points down in canvas,
    // so up-right means (cos θ, -sin θ))
    final theta = angleDegrees * math.pi / 180.0;
    final dirX = math.cos(theta);
    final dirY = -math.sin(theta);

    // Perpendicular unit vector (normal) for offsets between lines and wave offset
    final perpX = math.sin(theta);
    final perpY = math.cos(theta);

    // How far we need to march along the direction to span the whole rect
    final lengthAlong = size.width * dirX.abs() + size.height * dirY.abs();
    // How far we need to cover across the perpendicular to fill the rect
    final lengthPerp  = size.width * perpX.abs() + size.height * perpY.abs();

    final lineCount = (lengthPerp / spacing).ceil() + 2;

    // Wave number k = 2π / λ
    final k = 2 * math.pi / wavelength;
    const step = 0.75;

    // Start from bottom-left corner; marching along (dirX, dirY) covers the rect
    final originX = 0.0;
    final originY = size.height;

    for (int i = -lineCount; i <= lineCount; i++) {
      final path = Path();
      final baseOffset = i * spacing;

      bool isFirstPoint = true;

      for (double s = 0; s <= lengthAlong; s += step) {
        // Base position along the direction
        final baseX = originX + s * dirX;
        final baseY = originY + s * dirY;

        // Sinusoidal offset applied along the perpendicular
        final wave = amplitude * math.sin(k * s);

        // Add both the wave offset and the inter-line offset
        final x = baseX + (wave + baseOffset) * perpX;
        final y = baseY + (wave + baseOffset) * perpY;

        if (isFirstPoint) {
          path.moveTo(x, y);
          isFirstPoint = false;
        } else {
          path.lineTo(x, y);
        }
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant WavyPatternPainter old) {
    return old.patternColor != patternColor ||
        old.lineWidth != lineWidth ||
        old.spacing != spacing ||
        old.amplitude != amplitude ||
        old.wavelength != wavelength ||
        old.angleDegrees != angleDegrees;
  }
}

/// Widget that displays wavy background pattern
/// The pattern is only visible in areas where child widgets don't overlay it
class WavyBackgroundPattern extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final Color patternColor;
  final double angleDegrees;

  const WavyBackgroundPattern({
    super.key,
    required this.child,
    this.backgroundColor = Colours.base1,
    this.patternColor = Colours.surfaceWhite1,
    this.angleDegrees = 30,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background pattern layer - painted first
          CustomPaint(
            painter: WavyPatternPainter(
              patternColor: patternColor,
              angleDegrees: angleDegrees,
            ),
          ),
          // Child widget layer - overlays and hides the pattern underneath
          // Widgets with opaque backgrounds will completely cover the pattern
          child,
        ],
      ),
    );
  }
}
