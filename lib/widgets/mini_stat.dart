import 'package:flutter/material.dart';
import '../theme.dart';

class MiniStat extends StatelessWidget {
  final IconData icon;
  final String? value;
  final String? unit;
  final String label;
  final Color? swatch;

  const MiniStat({super.key, required this.icon, this.value, this.unit, required this.label, this.swatch});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(kRadiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 18, color: AppColors.accent),
              if (swatch != null)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(color: swatch, shape: BoxShape.circle, border: Border.all(color: AppColors.borderStrong)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (value != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: value, style: AppFonts.display(size: 22, color: AppColors.accent)),
                    if (unit != null) TextSpan(text: ' $unit', style: AppFonts.mono(size: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          Text(label.toUpperCase(), style: AppFonts.mono(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
