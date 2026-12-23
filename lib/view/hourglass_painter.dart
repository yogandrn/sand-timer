import 'package:flutter/material.dart';

class HourglassPainter extends CustomPainter {
  const HourglassPainter({
    required this.progress,
    required this.sand,
    required this.frame,
  });

  final double progress;
  final Color sand;
  final Color frame;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, mid = h / 2;
    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w / 2, mid)
      ..close();
    final bottom = Path()
      ..moveTo(w / 2, mid)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final fill = Paint()..color = sand;

    void pour(Path bulb, Rect level) {
      canvas
        ..save()
        ..clipPath(bulb)
        ..drawRect(level, fill)
        ..restore();
    }

    // shortcut: tinggi pasir linear (bukan luas), ubah bila perlu visual akurat.
    pour(top, Rect.fromLTRB(0, mid * progress, w, mid));
    pour(bottom, Rect.fromLTRB(0, h - mid * progress, w, h));

    final line = Paint()
      ..color = frame
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(top, line)
      ..drawPath(bottom, line);
  }

  @override
  bool shouldRepaint(HourglassPainter old) =>
      old.progress != progress || old.sand != sand || old.frame != frame;
}
