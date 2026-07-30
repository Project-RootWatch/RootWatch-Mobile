import 'package:flutter/material.dart';
import '../theme.dart';

class MetricChip extends StatelessWidget {
  final String level;
  final String value;
  final String label;

  const MetricChip({super.key, required this.level, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(level);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(kRadiusControl),
        ),
        child: Column(
          children: [
            Text(value, style: AppFonts.display(size: 15, color: color)),
            const SizedBox(height: 4),
            Text(label.toUpperCase(), style: AppFonts.mono(color: AppColors.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
