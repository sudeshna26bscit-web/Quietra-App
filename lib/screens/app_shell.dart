import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'log_detail_screen.dart';
import 'log_noise_screen.dart';
import 'logs_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
  });

  final NoiseLogStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _openLogForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => LogNoiseScreen(store: widget.store),
      ),
    );
  }

  void _openLogDetail(NoiseLog log) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LogDetailScreen(store: widget.store, logId: log.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        store: widget.store,
        onOpenLogForm: _openLogForm,
        onOpenLogsTab: () => setState(() => _currentIndex = 1),
        onSelectLog: _openLogDetail,
      ),
      LogsScreen(
        store: widget.store,
        onSelectLog: _openLogDetail,
      ),
      InsightsScreen(store: widget.store),
      SettingsScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      floatingActionButton: (_currentIndex == 0 || _currentIndex == 1)
          ? FloatingActionButton.extended(
              onPressed: _openLogForm,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Log Noise',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
