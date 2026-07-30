import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../api/client.dart';
import '../widgets/moisture_trend_chart.dart';
import '../widgets/mini_stat.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final _api = ApiClient();
  List<dynamic> _history = [];
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _load();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _load());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await _api.getReadingHistory(limit: 100);
      if (mounted) setState(() => _history = data);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final values = _history.map((r) => (r['soil_moisture'] as num).toDouble()).toList();
    final min = values.isEmpty ? null : values.reduce((a, b) => a < b ? a : b);
    final max = values.isEmpty ? null : values.reduce((a, b) => a > b ? a : b);
    final avg = values.isEmpty ? null : (values.reduce((a, b) => a + b) / values.length).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Trends', style: AppFonts.display(size: 22, color: AppColors.accent)),
        const SizedBox(height: 4),
        Text('SOIL MOISTURE OVER TIME', style: AppFonts.mono()),
        const SizedBox(height: 16),
        MoistureTrendChart(data: _history),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: MiniStat(icon: Icons.show_chart, value: min == null ? '—' : '${min.round()}', unit: '%', label: 'Min')),
            const SizedBox(width: 12),
            Expanded(child: MiniStat(icon: Icons.show_chart, value: avg == null ? '—' : '$avg', unit: '%', label: 'Avg')),
            const SizedBox(width: 12),
            Expanded(child: MiniStat(icon: Icons.show_chart, value: max == null ? '—' : '${max.round()}', unit: '%', label: 'Max')),
          ],
        ),
      ],
    );
  }
}
