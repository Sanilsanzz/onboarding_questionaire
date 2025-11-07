import 'package:flutter/material.dart';

/// Custom painter for stamp-like perforated border effect
class StampBorderPainter extends CustomPainter {
  final Color borderColor;
  final double borderWidth;
  final double notchSize;
  final double notchSpacing;

  const StampBorderPainter({
    this.borderColor = Colors.white,
    this.borderWidth = 2.0,
    this.notchSize = 4.0,
    this.notchSpacing = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final notchesPerSide = ((size.width + size.height) * 2 / (notchSize + notchSpacing)).floor();

    // Top edge with notches
    _drawEdgeWithNotches(
      path,
      Offset(0, 0),
      Offset(size.width, 0),
      notchesPerSide ~/ 4,
    );

    // Right edge with notches
    _drawEdgeWithNotches(
      path,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      notchesPerSide ~/ 4,
    );

    // Bottom edge with notches
    _drawEdgeWithNotches(
      path,
      Offset(size.width, size.height),
      Offset(0, size.height),
      notchesPerSide ~/ 4,
    );

    // Left edge with notches
    _drawEdgeWithNotches(
      path,
      Offset(0, size.height),
      Offset(0, 0),
      notchesPerSide ~/ 4,
    );

    canvas.drawPath(path, paint);
  }

  void _drawEdgeWithNotches(Path path, Offset start, Offset end, int notchCount) {
    final totalDistance = (end - start).distance;
    if (totalDistance == 0 || notchCount == 0) {
      path.moveTo(start.dx, start.dy);
      path.lineTo(end.dx, end.dy);
      return;
    }
    
    final direction = (end - start) / totalDistance;
    final perpendicular = Offset(-direction.dy, direction.dx);
    final spacing = totalDistance / (notchCount + 1);

    path.moveTo(start.dx, start.dy);

    for (int i = 1; i <= notchCount; i++) {
      final notchCenter = start + direction * (spacing * i);
      final notchStart = notchCenter - direction * (notchSpacing / 2);
      final notchEnd = notchCenter + direction * (notchSpacing / 2);
      
      // Draw line to notch start
      path.lineTo(notchStart.dx, notchStart.dy);
      
      // Draw semi-circle notch outward (perforation effect)
      final notchRadius = notchSize / 2;
      final outwardOffset = perpendicular * notchRadius;
      
      // Create semi-circle arc pointing outward
      path.moveTo(notchStart.dx, notchStart.dy);
      path.quadraticBezierTo(
        notchCenter.dx + outwardOffset.dx,
        notchCenter.dy + outwardOffset.dy,
        notchEnd.dx,
        notchEnd.dy,
      );
      
      path.moveTo(notchEnd.dx, notchEnd.dy);
    }

    path.lineTo(end.dx, end.dy);
  }

  @override
  bool shouldRepaint(covariant StampBorderPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.notchSize != notchSize ||
      oldDelegate.notchSpacing != notchSpacing;
}

/// Widget that applies stamp-like border to its child
class StampBorder extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double borderWidth;
  final double notchSize;
  final double notchSpacing;

  const StampBorder({
    super.key,
    required this.child,
    this.borderColor = Colors.white,
    this.borderWidth = 2.0,
    this.notchSize = 4.0,
    this.notchSpacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: StampBorderPainter(
        borderColor: borderColor,
        borderWidth: borderWidth,
        notchSize: notchSize,
        notchSpacing: notchSpacing,
      ),
      child: child,
    );
  }
}

