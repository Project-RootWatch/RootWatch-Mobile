import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../api/client.dart';
import '../plant_health.dart';
import '../time_format.dart';
import '../widgets/status_pill.dart';
import '../widgets/metric_chip.dart';

class PlantScreen extends StatefulWidget {
  const PlantScreen({super.key});

  @override
  State<PlantScreen> createState() => _PlantScreenState();
}

class _PlantScreenState extends State<PlantScreen> {
  final _api = ApiClient();
  final _picker = ImagePicker();

  File? _photo;
  Map<String, dynamic>? _scan;
  List<dynamic> _history = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final data = await _api.getPlantHealthHistory(limit: 6);
      if (mounted) setState(() => _history = data);
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      _photo = File(picked.path);
      _scan = null;
      _error = null;
    });
    _analyze();
  }

  Future<void> _analyze() async {
    if (_photo == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _api.postPlantHealth(_photo!);
      setState(() => _scan = result);
      _loadHistory();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.accent),
              title: Text('Take photo', style: AppFonts.sans(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.accent),
              title: Text('Choose from gallery', style: AppFonts.sans(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Plant Health', style: AppFonts.display(size: 22, color: AppColors.accent)),
        const SizedBox(height: 4),
        Text('GEMINI VISION ANALYSIS', style: AppFonts.mono()),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(kRadiusCard),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _photo != null
                        ? Image.file(_photo!, fit: BoxFit.cover)
                        : InkWell(
                            onTap: _showSourcePicker,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.camera_alt_outlined, color: AppColors.textMuted, size: 28),
                                const SizedBox(height: 10),
                                Text('Tap to add a leaf photo', style: AppFonts.mono()),
                              ],
                            ),
                          ),
                  ),
                  if (_scan != null)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: StatusPill(level: overallScanLevel(_scan!), label: capitalize(overallScanLevel(_scan!))),
                    ),
                ],
              ),
              InkWell(
                onTap: _showSourcePicker,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
                  child: Text(
                    _loading ? 'ANALYZING...' : (_photo != null ? 'CHOOSE A DIFFERENT PHOTO' : 'CHOOSE PHOTO'),
                    textAlign: TextAlign.center,
                    style: AppFonts.mono(color: AppColors.accent),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: AppFonts.sans(color: AppColors.statusCritical, size: 13)),
          ),
        if (_scan != null) ...[
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.statusGood, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_scan!['headline'], style: AppFonts.sinhala(size: 15, weight: FontWeight.w600, color: AppColors.statusGood)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_scan!['description'], style: AppFonts.sinhala(size: 14, color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              MetricChip(level: diseaseLevel(_scan!['disease']), value: capitalize(_scan!['disease']), label: 'Disease'),
              const SizedBox(width: 10),
              MetricChip(level: stressLevel(_scan!['stress']), value: capitalize(_scan!['stress']), label: 'Stress'),
              const SizedBox(width: 10),
              MetricChip(level: growthLevel(_scan!['growth']), value: capitalize(_scan!['growth']), label: 'Growth'),
            ],
          ),
        ],
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('PREVIOUS SCANS', style: AppFonts.mono()),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _history.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final s = _history[i];
                final level = overallScanLevel(s);
                final color = AppColors.statusColor(level);
                return Container(
                  width: 88,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(kRadiusControl),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.eco_outlined, color: color, size: 18),
                      const SizedBox(height: 6),
                      Text(formatRelativeTime(s['created_at']), style: AppFonts.mono(), textAlign: TextAlign.center),
                      Text(capitalize(level), style: AppFonts.mono(size: 11, weight: FontWeight.w600, color: color)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
