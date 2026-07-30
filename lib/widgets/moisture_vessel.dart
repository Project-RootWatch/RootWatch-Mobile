import 'package:flutter/material.dart';
import '../theme.dart';

class MoistureVessel extends StatelessWidget {
  final double value;

  const MoistureVessel({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(120, 170),
      painter: _VesselPainter(value: value.clamp(0, 100)),
    );
  }
}

class _VesselPainter extends CustomPainter {
  final double value;
  static const vesselTop = 20.0;
  static const vesselBottom = 150.0;
  static const vesselHeight = vesselBottom - vesselTop;

  _VesselPainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final fillY = vesselBottom - (value / 100) * vesselHeight;
    final vesselRect = RRect.fromRectAndRadius(const Rect.fromLTWH(28, vesselTop, 64, vesselHeight), const Radius.circular(10));

    // sprout
    final sproutPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final sproutPath = Path()
      ..moveTo(60, 4)
      ..cubicTo(52, 10, 52, 18, 60, 24)
      ..cubicTo(68, 18, 68, 10, 60, 4);
    canvas.drawPath(sproutPath, sproutPaint);

    // vessel outline
    canvas.drawRRect(
      vesselRect,
      Paint()
        ..color = AppColors.borderStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // fill (clipped to vessel shape)
    canvas.save();
    canvas.clipRRect(vesselRect);
    canvas.drawRect(
      Rect.fromLTRB(28, fillY, 92, vesselBottom),
      Paint()..color = AppColors.accentSoft,
    );
    canvas.restore();

    // fill line
    canvas.drawLine(
      Offset(28, fillY),
      Offset(92, fillY),
      Paint()
        ..color = AppColors.accent
        ..strokeWidth = 1.5,
    );

    // dot texture
    final dotPaint = Paint()..color = AppColors.accent.withValues(alpha: 0.35);
    for (var col = 0; col < 4; col++) {
      for (var row = 0; row < 6; row++) {
        final cx = 38.0 + col * 15;
        final cy = fillY + 10 + row * 18;
        if (cy > vesselBottom - 8) continue;
        canvas.drawCircle(Offset(cx, cy), 1, dotPaint);
      }
    }

    // value label
    final textPainter = TextPainter(
      text: TextSpan(text: '${value.round()}%', style: AppFonts.mono(size: 10, color: AppColors.accent)),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(98, fillY - 6));
  }

  @override
  bool shouldRepaint(covariant _VesselPainter oldDelegate) => oldDelegate.value != value;
}
