import 'package:flutter/material.dart';
import '../theme.dart';
import '../status.dart';
import '../time_format.dart';
import '../widgets/moisture_vessel.dart';
import '../widgets/status_pill.dart';
import '../widgets/mini_stat.dart';
import '../widgets/status_banner.dart';

class SoilScreen extends StatelessWidget {
  final Map<String, dynamic>? current;
  final RiskStatus status;

  const SoilScreen({super.key, required this.current, required this.status});

  String _leafColorLabel(Map<String, dynamic> color) {
    final r = color['r'] as int, g = color['g'] as int, b = color['b'] as int;
    if (g > r && g > b) return 'Healthy green';
    if (r > g && r > b) return 'Reddish - check stress';
    return 'Mixed tone';
  }

  @override
  Widget build(BuildContext context) {
    final c = current;
    if (c == null) {
      return Center(child: Text('Waiting for the first sensor reading...', style: AppFonts.mono()));
    }

    final color = c['color'] as Map<String, dynamic>?;
    final swatch = color != null ? Color.fromARGB(255, color['r'], color['g'], color['b']) : null;
    final leafLabel = color != null ? _leafColorLabel(color) : 'Color sensor not connected';

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (status.level != 'good')
          StatusBanner(
            level: status.level,
            icon: Icons.warning_amber_rounded,
            title: status.label,
            subtitle: Text(
              'Threshold check · LSTM forecast lands in a later step',
              style: AppFonts.sans(size: 13, color: AppColors.textSecondary),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              MoistureVessel(value: (c['soil_moisture'] as num).toDouble()),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: '${(c['soil_moisture'] as num).round()}', style: AppFonts.display(size: 56, color: AppColors.accent)),
                    TextSpan(text: '%', style: AppFonts.display(size: 24, color: AppColors.accentStrong)),
                  ],
                ),
              ),
              Text('SOIL MOISTURE', style: AppFonts.mono()),
              const SizedBox(height: 12),
              StatusPill(level: status.level, label: status.level == 'good' ? 'Normal' : 'Caution'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(child: MiniStat(icon: Icons.thermostat, value: '${c['temperature']}', unit: '°C', label: 'Temp')),
              const SizedBox(width: 12),
              Expanded(child: MiniStat(icon: Icons.wb_sunny_outlined, value: '${(c['light_level'] as num).round()}', unit: '%', label: 'Light')),
              const SizedBox(width: 12),
              Expanded(child: MiniStat(icon: Icons.eco_outlined, swatch: swatch, label: leafLabel)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.statusGood, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('LIVE · UPDATED ${formatRelativeTime(c['timestamp']).toUpperCase()} · ESP32-C6 FIELD UNIT #1', style: AppFonts.mono()),
            ],
          ),
        ),
      ],
    );
  }
}
