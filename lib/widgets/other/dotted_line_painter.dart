import 'package:flutter/material.dart';

class DottedLinePainter extends CustomPainter {
  final Color color;
  final double dashHeight;
  final double dashWidth;
  final double spacing;

  DottedLinePainter({
    required this.color,
    this.dashHeight = 8.0,
    this.dashWidth = 2.0,
    this.spacing = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = dashWidth
      ..style = PaintingStyle.stroke;

    double startY = 0;
    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + spacing;
    }
  }

  @override
  bool shouldRepaint(DottedLinePainter oldDelegate) => false;
}
