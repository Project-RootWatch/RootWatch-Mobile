import 'package:flutter/material.dart';
import '../theme.dart';
import '../api/client.dart';
import '../time_format.dart';

const Map<String, IconData> _icons = {
  'reading': Icons.show_chart,
  'irrigation': Icons.water_drop_outlined,
  'plant_scan': Icons.eco_outlined,
};

const Map<String, String> _colorKeys = {
  'reading': 'accent',
  'irrigation': 'good',
  'plant_scan': 'good',
};

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _api = ApiClient();
  List<dynamic> _events = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _api.getActivity(limit: 20);
      if (mounted) setState(() => _events = data);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Activity Log', style: AppFonts.display(size: 22, color: AppColors.accent)),
        const SizedBox(height: 4),
        Text('READINGS, IRRIGATIONS, SCANS', style: AppFonts.mono()),
        const SizedBox(height: 16),
        if (_events.isEmpty) Text('No activity yet', style: AppFonts.mono()),
        for (var i = 0; i < _events.length; i++) _LogItem(event: _events[i], isLast: i == _events.length - 1),
      ],
    );
  }
}

class _LogItem extends StatelessWidget {
  final dynamic event;
  final bool isLast;

  const _LogItem({required this.event, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final type = event['type'] as String;
    final icon = _icons[type] ?? Icons.show_chart;
    final colorKey = _colorKeys[type] ?? 'accent';
    final color = colorKey == 'good' ? AppColors.statusGood : AppColors.accent;
    final soft = colorKey == 'good' ? AppColors.statusGoodSoft : AppColors.accentSoft;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: soft, shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: 0.4))),
                child: Icon(icon, size: 14, color: color),
              ),
              if (!isLast) Expanded(child: Container(width: 1, color: AppColors.border, margin: const EdgeInsets.only(top: 4))),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event['label'], style: AppFonts.sans(size: 14, weight: FontWeight.w500)),
                  const SizedBox(height: 3),
                  Text(formatRelativeTime(event['timestamp']).toUpperCase(), style: AppFonts.mono()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
