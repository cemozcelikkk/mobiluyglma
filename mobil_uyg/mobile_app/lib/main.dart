import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'screens/home_shell_screen.dart';
import 'services/person_api_service.dart';

void main() {
  runApp(const ItsmApp());
}

/// ITSM Kişi Yönetim Sistemi kök widget'ı.
/// Açık (Light) ve Koyu (Dark) tema durumunu basit `setState` ile yönetir.
class ItsmApp extends StatefulWidget {
  final PersonApiService? apiService;

  const ItsmApp({super.key, this.apiService});

  @override
  State<ItsmApp> createState() => _ItsmAppState();
}

class _ItsmAppState extends State<ItsmApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITSM Kişi Yönetim Sistemi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: HomeShellScreen(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
        apiService: widget.apiService,
      ),
    );
  }
}
