import 'package:flutter/material.dart';

class GaugePainter extends CustomPainter {
  final double percentage;
  final Color color;
  final String label;

  GaugePainter({
    required this.percentage,
    required this.color,
    required this.label,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = -3.14159 / 2;
    const sweepAngle = 3.14159;

    final paint = Paint()
      ..color = const Color(0xFF3A4557)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width / 2 - 8,
      ),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width / 2 - 8,
      ),
      startAngle,
      sweepAngle * (percentage / 100),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(GaugePainter oldDelegate) =>
      oldDelegate.percentage != percentage;
}