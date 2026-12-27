import 'dart:math' as math;

import 'package:flutter/material.dart';

class DiagramPage extends StatelessWidget {
  const DiagramPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final title in const ['波形', '受力', '光路', '电路'])
            Card(
              child: Column(children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: AspectRatio(
                    aspectRatio: 2,
                    child: CustomPaint(painter: _DiagramPainter(title)),
                  ),
                ),
              ]),
            ),
        ],
      );
}

class _DiagramPainter extends CustomPainter {
  const _DiagramPainter(this.title);
  final String title;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.teal.shade800;

    void line(double left, double top, double right, double bottom) =>
        canvas.drawLine(Offset(left, top), Offset(right, bottom), pen);

    void arrow(Offset start, Offset end) {
      canvas.drawLine(start, end, pen);
      final angle = (end - start).direction;
      for (final delta in [-0.45, 0.45]) {
        canvas.drawLine(end, end - Offset.fromDirection(angle + delta, 9), pen);
      }
    }

    void label(String text, double left, double top) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: const TextStyle(color: Colors.black87, fontSize: 13)),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(left, top));
      painter.dispose();
    }

    switch (title) {
      case '波形':
        line(20, 80, 300, 80);
        line(20, 20, 20, 140);
        final wave = Path()..moveTo(20, 80);
        for (var step = 1; step <= 280; step++) {
          wave.lineTo(20.0 + step, 80 - 40 * math.sin(step * math.pi / 70));
        }
        canvas.drawPath(wave, pen);
        label('A = 2 cm', 25, 14);
        label('λ = 4 m', 115, 132);
      case '受力':
        canvas.drawRect(const Rect.fromLTWH(135, 60, 50, 40), pen);
        arrow(const Offset(160, 60), const Offset(160, 10));
        arrow(const Offset(160, 100), const Offset(160, 150));
        arrow(const Offset(185, 80), const Offset(265, 80));
        arrow(const Offset(135, 80), const Offset(103, 80));
        label('N = 19.6 N', 170, 20);
        label('G = 19.6 N', 170, 119);
        label('F = 10 N', 200, 55);
        label('f = 4 N', 45, 55);
        label('2 kg', 145, 70);
      case '光路':
        line(20, 125, 300, 125);
        line(160, 12, 160, 125);
        arrow(const Offset(60, 25), const Offset(160, 125));
        arrow(const Offset(160, 125), const Offset(260, 25));
        label('45°', 124, 51);
        label('45°', 172, 51);
        label('平面镜', 140, 131);
      case '电路':
        line(50, 40, 125, 40);
        canvas.drawRect(const Rect.fromLTWH(125, 30, 70, 20), pen);
        line(195, 40, 270, 40);
        line(270, 40, 270, 115);
        line(270, 115, 167, 115);
        line(167, 104, 167, 126);
        line(153, 95, 153, 135);
        line(153, 115, 50, 115);
        line(50, 115, 50, 40);
        arrow(const Offset(65, 40), const Offset(100, 40));
        label('R = 6 Ω', 135, 6);
        label('I = 2 A', 62, 50);
        label('12 V', 145, 137);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DiagramPainter oldDelegate) => oldDelegate.title != title;
}
