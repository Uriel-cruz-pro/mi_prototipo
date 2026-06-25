import 'dart:math';
import 'package:flutter/material.dart';

class ParticulasFondo extends StatefulWidget {
  const ParticulasFondo({super.key});

  @override
  State<ParticulasFondo> createState() => _ParticulasFondoState();
}

class _ParticulasFondoState extends State<ParticulasFondo>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _Painter(controller.value),
          child: Container(),
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class _Painter extends CustomPainter {
  final double value;
  final random = Random();

  _Painter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent.withOpacity(0.25);

    for (int i = 0; i < 35; i++) {
      final x = (i * 50.0 + value * 200) % size.width;
      final y = (i * 80.0 + value * 300) % size.height;

      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}