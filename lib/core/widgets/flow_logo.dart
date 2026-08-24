import 'dart:math' as math;
import 'package:flutter/material.dart';

class FlowLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isVertical;
  final Color? textColor;
  final double? fontSize;

  const FlowLogo({
    super.key,
    this.size = 40.0,
    this.showText = true,
    this.isVertical = false,
    this.textColor,
    this.fontSize,
  });

  const FlowLogo.emblemOnly({
    super.key,
    this.size = 40.0,
  })  : showText = false,
        isVertical = false,
        textColor = null,
        fontSize = null;

  @override
  Widget build(BuildContext context) {
    const brandCyan = Color(0xFF00A5CF);
    final calculatedFontSize = fontSize ?? (size * 0.72);
    final effectiveTextColor = textColor ?? brandCyan;

    final emblem = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WheelEmblemPainter(),
      ),
    );

    if (!showText) {
      return emblem;
    }

    final textWidget = Text(
      'FLOW',
      style: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: calculatedFontSize,
        fontWeight: FontWeight.w900,
        color: effectiveTextColor,
        letterSpacing: 1.2,
      ),
    );

    if (isVertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          emblem,
          SizedBox(height: size * 0.25),
          textWidget,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        emblem,
        SizedBox(width: size * 0.28),
        textWidget,
      ],
    );
  }
}

class _WheelEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Outer Dark Tire Ring
    final tirePaint = Paint()
      ..color = const Color(0xFF1C1B2E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, tirePaint);

    // 2. Inner Cyan Rim Disc
    final rimRadius = radius * 0.76;
    final rimPaint = Paint()
      ..color = const Color(0xFF00A5CF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, rimRadius, rimPaint);

    // 3. 6 White Alloy Spokes
    final spokePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = math.max(1.5, size.width * 0.052)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 3; i++) {
      final angle = i * (math.pi / 3);
      final dx = math.cos(angle) * (rimRadius - (size.width * 0.02));
      final dy = math.sin(angle) * (rimRadius - (size.width * 0.02));
      canvas.drawLine(center - Offset(dx, dy), center + Offset(dx, dy), spokePaint);
    }

    // 4. Center Hub Cyan Fill
    final hubRadius = radius * 0.30;
    final hubFillPaint = Paint()
      ..color = const Color(0xFF00A5CF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, hubRadius, hubFillPaint);

    // 5. Center Hub White Ring Outline
    final hubOutlinePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = math.max(1.5, size.width * 0.048)
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, hubRadius * 0.82, hubOutlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
