import 'package:flutter/material.dart';
import '../theme.dart';

class StatusPill extends StatelessWidget {
  final String level;
  final String label;

  const StatusPill({super.key, required this.level, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.statusSoft(level),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label.toUpperCase(), style: AppFonts.mono(size: 11, weight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
