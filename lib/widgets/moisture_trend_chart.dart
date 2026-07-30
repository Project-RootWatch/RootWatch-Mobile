import 'package:flutter/material.dart';
import '../theme.dart';
import '../time_format.dart';

class MoistureTrendChart extends StatefulWidget {
  final List<dynamic> data;

  const MoistureTrendChart({super.key, required this.data});

  @override
  State<MoistureTrendChart> createState() => _MoistureTrendChartState();
}

class _MoistureTrendChartState extends State<MoistureTrendChart> {
  int? _hoverIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(kRadiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SOIL MOISTURE — LAST ${widget.data.length} READINGS', style: AppFonts.mono()),
          const SizedBox(height: 14),
          if (widget.data.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('No readings yet', style: AppFonts.sans(color: AppColors.textMuted))),
            )
          else
            SizedBox(
              height: 240,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onPanUpdate: (details) => _updateHover(details.localPosition.dx, constraints.maxWidth),
                    onPanEnd: (_) => setState(() => _hoverIndex = null),
                    onTapUp: (details) => _updateHover(details.localPosition.dx, constraints.maxWidth),
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, 240),
                      painter: _ChartPainter(data: widget.data, hoverIndex: _hoverIndex),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _updateHover(double dx, double width) {
    if (widget.data.isEmpty) return;
    final plotLeft = 36.0, plotRight = width - 8;
    final times = widget.data.map((d) => DateTime.parse(d['timestamp'] as String)).toList();
    final minT = times.first.millisecondsSinceEpoch.toDouble();
    final maxT = times.last.millisecondsSinceEpoch.toDouble();
    final span = (maxT - minT) == 0 ? 1 : (maxT - minT);

    int nearest = 0;
    double nearestDist = double.infinity;
    for (var i = 0; i < widget.data.length; i++) {
      final x = plotLeft + ((times[i].millisecondsSinceEpoch - minT) / span) * (plotRight - plotLeft);
      final dist = (x - dx).abs();
      if (dist < nearestDist) {
        nearestDist = dist;
        nearest = i;
      }
    }
    setState(() => _hoverIndex = nearest);
  }
}

class _ChartPainter extends CustomPainter {
  final List<dynamic> data;
  final int? hoverIndex;

  _ChartPainter({required this.data, required this.hoverIndex});

  @override
  void paint(Canvas canvas, Size size) {
    const plotLeft = 36.0;
    final plotRight = size.width - 8;
    const plotTop = 6.0;
    final plotBottom = size.height - 28;

    final gridPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (final tick in [0, 25, 50, 75, 100]) {
      final y = plotBottom - (tick / 100) * (plotBottom - plotTop);
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), gridPaint);
      final tp = TextPainter(text: TextSpan(text: '$tick%', style: AppFonts.mono(size: 9)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(0, y - 5));
    }

    final times = data.map((d) => DateTime.parse(d['timestamp'] as String).millisecondsSinceEpoch.toDouble()).toList();
    final minT = times.first;
    final maxT = times.last;
    final span = (maxT - minT) == 0 ? 1 : (maxT - minT);

    final points = <Offset>[];
    for (var i = 0; i < data.length; i++) {
      final moisture = (data[i]['soil_moisture'] as num).toDouble();
      final x = plotLeft + ((times[i] - minT) / span) * (plotRight - plotLeft);
      final y = plotBottom - (moisture / 100) * (plotBottom - plotTop);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // end dot + label
    final last = points.last;
    canvas.drawCircle(last, 5, Paint()..color = AppColors.accent);
    canvas.drawCircle(last, 5, Paint()..color = AppColors.surface..style = PaintingStyle.stroke..strokeWidth = 2);
    final lastValue = (data.last['soil_moisture'] as num).round();
    final endLabel = TextPainter(
      text: TextSpan(text: '$lastValue%', style: AppFonts.mono(size: 12, weight: FontWeight.w700, color: AppColors.textPrimary)),
      textDirection: TextDirection.ltr,
    )..layout();
    endLabel.paint(canvas, Offset(last.dx - endLabel.width - 8, last.dy - 20));

    // x-axis time labels
    final startLabel = TextPainter(
      text: TextSpan(text: formatClockTime(data.first['timestamp']), style: AppFonts.mono(size: 9)),
      textDirection: TextDirection.ltr,
    )..layout();
    startLabel.paint(canvas, Offset(plotLeft, size.height - 16));

    final endTimeLabel = TextPainter(
      text: TextSpan(text: formatClockTime(data.last['timestamp']), style: AppFonts.mono(size: 9)),
      textDirection: TextDirection.ltr,
    )..layout();
    endTimeLabel.paint(canvas, Offset(plotRight - endTimeLabel.width, size.height - 16));

    // hover crosshair + tooltip
    if (hoverIndex != null && hoverIndex! < points.length) {
      final hp = points[hoverIndex!];
      canvas.drawLine(
        Offset(hp.dx, plotTop),
        Offset(hp.dx, plotBottom),
        Paint()
          ..color = AppColors.borderStrong
          ..strokeWidth = 1,
      );
      canvas.drawCircle(hp, 5, Paint()..color = AppColors.accent);
      canvas.drawCircle(hp, 5, Paint()..color = AppColors.surface..style = PaintingStyle.stroke..strokeWidth = 2);

      final hoverValue = (data[hoverIndex!]['soil_moisture'] as num).round();
      final hoverTime = formatClockTime(data[hoverIndex!]['timestamp']);
      final tooltipText = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(text: '$hoverValue%\n', style: AppFonts.mono(size: 13, weight: FontWeight.w700, color: AppColors.accent)),
            TextSpan(text: hoverTime, style: AppFonts.mono(size: 10, color: AppColors.textMuted)),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      final tooltipX = (hp.dx - tooltipText.width / 2 - 8).clamp(0, size.width - tooltipText.width - 16);
      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(tooltipX.toDouble(), 0, tooltipText.width + 16, tooltipText.height + 12),
        const Radius.circular(8),
      );
      canvas.drawRRect(tooltipRect, Paint()..color = AppColors.surface2);
      canvas.drawRRect(tooltipRect, Paint()..color = AppColors.borderStrong..style = PaintingStyle.stroke);
      tooltipText.paint(canvas, Offset(tooltipX + 8, 6));
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => oldDelegate.hoverIndex != hoverIndex || oldDelegate.data != data;
}
