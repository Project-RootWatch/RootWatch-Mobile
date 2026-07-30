import 'dart:async';
import 'package:flutter/material.dart';
import 'theme.dart';
import 'status.dart';
import 'api/client.dart';
import 'screens/soil_screen.dart';
import 'screens/chart_screen.dart';
import 'screens/plant_screen.dart';
import 'screens/water_screen.dart';
import 'screens/log_screen.dart';
import 'widgets/status_pill.dart';

void main() {
  runApp(const RootWatchApp());
}

class RootWatchApp extends StatelessWidget {
  const RootWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RootWatch',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _api = ApiClient();
  int _activeTab = 0;
  Map<String, dynamic>? _current;
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _loadCurrent();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _loadCurrent());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadCurrent() async {
    try {
      final data = await _api.getCurrentReading();
      if (mounted) setState(() => _current = data);
    } catch (_) {
      // Sensor readings poll silently in the background — a transient
      // network blip shouldn't interrupt whatever the user is doing.
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = getRiskStatus(_current);

    final screens = [
      SoilScreen(current: _current, status: status),
      const ChartScreen(),
      const PlantScreen(),
      const WaterScreen(),
      const LogScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('RootWatch', style: AppFonts.display(size: 20)),
            Text('Tomato · Plot A · Field Unit #1', style: AppFonts.mono()),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: StatusPill(level: status.level, label: status.label),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: screens[_activeTab],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: BottomNavigationBar(
          currentIndex: _activeTab,
          onTap: (i) => setState(() => _activeTab = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.bg,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: AppFonts.mono(size: 10, color: AppColors.accent),
          unselectedLabelStyle: AppFonts.mono(size: 10),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.grass_outlined), label: 'SOIL'),
            BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'CHART'),
            BottomNavigationBarItem(icon: Icon(Icons.eco_outlined), label: 'PLANT'),
            BottomNavigationBarItem(icon: Icon(Icons.water_drop_outlined), label: 'WATER'),
            BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'LOG'),
          ],
        ),
      ),
    );
  }
}
