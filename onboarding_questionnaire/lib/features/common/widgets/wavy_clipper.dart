import 'dart:math' as math;
import 'package:flutter/material.dart';

class WavyOutlineProgress extends StatelessWidget {
  const WavyOutlineProgress({
    super.key,
    required this.value,               
    this.height = 24,
    this.progressColor = Colors.purple,  
    this.restColor = Colors.white24,     
    this.strokeWidth = 2.0,
    this.amplitude = 5.0,
    this.wavelength = 28.0,
    this.trackColor = Colors.transparent,
  });

  final double value;
  final double height;
  final Color progressColor;
  final Color restColor;
  final double strokeWidth;
  final double amplitude;
  final double wavelength;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    assert(height >= strokeWidth + 2 * amplitude);

    return SizedBox(
      height: height,
      width: double.infinity, 
      child: CustomPaint(
        painter: _WaveDualPainter(
          fraction: value.clamp(0.0, 1.0),
          progressColor: progressColor,
          restColor: restColor,
          strokeWidth: strokeWidth,
          amplitude: amplitude,
          wavelength: wavelength,
          baseline: strokeWidth / 2 + amplitude,
        ),
      ),
    );
  }
}

class _WaveDualPainter extends CustomPainter {
  _WaveDualPainter({
    required this.fraction,     // 0..1
    required this.progressColor,
    required this.restColor,
    required this.strokeWidth,
    required this.amplitude,
    required this.wavelength,
    required this.baseline,
  });

  final double fraction;
  final Color progressColor;
  final Color restColor;
  final double strokeWidth;
  final double amplitude;
  final double wavelength;
  final double baseline;

  @override
  void paint(Canvas canvas, Size size) {
    // Common paint config
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Build one path
    final path = Path()..moveTo(0, baseline);
    final k = 2 * math.pi / wavelength;
    const step = 0.75;
    for (double x = 0; x <= size.width; x += step) {
      final y = baseline + amplitude * math.sin(k * x);
      path.lineTo(x, y);
    }

    // 1) Draw remainder (full width)
    canvas.drawPath(path, basePaint..color = restColor);

    // 2) Draw progress (clipped to left fraction)
    if (fraction > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width * fraction, size.height));
      canvas.drawPath(path, basePaint..color = progressColor);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WaveDualPainter old) =>
      old.fraction != fraction ||
      old.progressColor != progressColor ||
      old.restColor != restColor ||
      old.strokeWidth != strokeWidth ||
      old.amplitude != amplitude ||
      old.wavelength != wavelength ||
      old.baseline != baseline;
}
