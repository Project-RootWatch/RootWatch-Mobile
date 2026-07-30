import 'package:flutter/material.dart';
import '../theme.dart';

class StatusBanner extends StatelessWidget {
  final String level;
  final IconData icon;
  final String title;
  final Widget? subtitle;

  const StatusBanner({super.key, required this.level, required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(level);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.statusSoft(level),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(kRadiusCard),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppFonts.sans(size: 14, weight: FontWeight.w600, color: color)),
                if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 4), child: subtitle!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
