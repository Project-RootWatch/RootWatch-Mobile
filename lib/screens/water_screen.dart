import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../api/client.dart';
import '../time_format.dart';
import '../widgets/status_pill.dart';
import '../widgets/status_banner.dart';
import '../widgets/hold_to_trigger.dart';

const _holdTriggerDuration = 30;

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  final _api = ApiClient();
  String _lang = 'si';
  Map<String, dynamic>? _advisory;
  bool _advisoryLoading = false;
  String? _advisoryError;
  Map<String, dynamic>? _lastCommand;
  String? _triggerError;
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _loadAdvisory();
    _loadStatus();
    _statusTimer = Timer.periodic(const Duration(seconds: 10), (_) => _loadStatus());
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAdvisory() async {
    setState(() {
      _advisoryLoading = true;
      _advisoryError = null;
    });
    try {
      final data = await _api.postAdvisory();
      setState(() => _advisory = data);
    } catch (e) {
      setState(() => _advisoryError = e.toString());
    } finally {
      setState(() => _advisoryLoading = false);
    }
  }

  Future<void> _loadStatus() async {
    try {
      final data = await _api.getIrrigationStatus();
      if (mounted) setState(() => _lastCommand = data['last_command']);
    } catch (_) {}
  }

  Future<void> _handleHoldComplete() async {
    setState(() => _triggerError = null);
    try {
      final command = await _api.postIrrigationTrigger(_holdTriggerDuration);
      setState(() => _lastCommand = command);
    } catch (e) {
      setState(() => _triggerError = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = _advisory?['status']?['level'] ?? 'good';
    final label = _advisory?['status']?['label'] ?? '';

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Advisory', style: AppFonts.display(size: 22, color: AppColors.accent)),
                  const SizedBox(height: 4),
                  Text('GEMINI AI · SINHALA / ENGLISH', style: AppFonts.mono()),
                ],
              ),
              _LangToggle(lang: _lang, onChange: (v) => setState(() => _lang = v)),
            ],
          ),
        ),
        if (_advisoryLoading)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text('LOADING ADVISORY...', style: AppFonts.mono()),
          ),
        if (_advisoryError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(_advisoryError!, style: AppFonts.sans(color: AppColors.statusCritical, size: 13)),
          ),
        if (_advisory != null)
          StatusBanner(
            level: level,
            icon: level == 'good' ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            title: level == 'good' ? label : 'Action required',
            subtitle: Text(
              _lang == 'si' ? _advisory!['advisory']['sinhala'] : _advisory!['advisory']['english'],
              style: _lang == 'si'
                  ? AppFonts.sinhala(size: 13, color: AppColors.textSecondary, height: 1.5)
                  : AppFonts.sans(size: 13, color: AppColors.textSecondary),
            ),
          ),
        Center(
          child: TextButton(
            onPressed: _advisoryLoading ? null : _loadAdvisory,
            child: Text('REFRESH ADVISORY', style: AppFonts.mono(color: AppColors.accent)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Text('IRRIGATION CONTROL', style: AppFonts.mono()),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(kRadiusCard),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LAST COMMAND', style: AppFonts.mono()),
                      const SizedBox(height: 8),
                      if (_lastCommand != null) ...[
                        StatusPill(
                          level: _lastCommand!['picked_up'] == true ? 'good' : 'warning',
                          label: _lastCommand!['picked_up'] == true ? 'Sent to device' : 'Waiting for device',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${formatRelativeTime(_lastCommand!['requested_at']).toUpperCase()} · ${_lastCommand!['duration_seconds']}S',
                          style: AppFonts.mono(),
                        ),
                      ] else
                        Text('No commands sent yet', style: AppFonts.mono()),
                    ],
                  ),
                ),
                const Icon(Icons.water_drop_outlined, color: AppColors.accent),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(kRadiusCard),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AUTO MODE (LSTM)', style: AppFonts.mono()),
                      const SizedBox(height: 6),
                      Text(
                        'Available once the LSTM model is integrated',
                        style: AppFonts.sans(size: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(value: false, onChanged: null, activeThumbColor: AppColors.statusGood),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
          child: Column(
            children: [
              Text('MANUAL OVERRIDE', style: AppFonts.mono()),
              const SizedBox(height: 6),
              Text(
                'Hold 3 seconds to trigger irrigation ($_holdTriggerDuration s)',
                style: AppFonts.sans(size: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              HoldToTrigger(onComplete: _handleHoldComplete),
              if (_triggerError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_triggerError!, style: AppFonts.sans(color: AppColors.statusCritical, size: 13)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LangToggle extends StatelessWidget {
  final String lang;
  final ValueChanged<String> onChange;

  const _LangToggle({required this.lang, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(999)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _langButton('සිංහල', 'si'),
          _langButton('EN', 'en'),
        ],
      ),
    );
  }

  Widget _langButton(String text, String value) {
    final active = lang == value;
    return InkWell(
      onTap: () => onChange(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: active ? AppColors.surface2 : Colors.transparent,
        child: Text(text, style: AppFonts.mono(size: 11, weight: FontWeight.w600, color: active ? AppColors.accent : AppColors.textMuted)),
      ),
    );
  }
}
