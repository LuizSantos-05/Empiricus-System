import 'package:flutter/material.dart';

import 'controllers/sistema_controller.dart';
import 'routes/app_routes.dart';

void main() {
  runApp(const EmpiricusApp());
}

class EmpiricusApp extends StatefulWidget {
  const EmpiricusApp({super.key});

  @override
  State<EmpiricusApp> createState() => _EmpiricusAppState();
}

class _EmpiricusAppState extends State<EmpiricusApp> {
  final _controller = SistemaController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => MaterialApp(
        title: 'Empiricus System',
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.login,
        routes: AppRoutes.routes(_controller),
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: _controller.themeMode,
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    const seedColor = Color(0xFF176B57);
    final background = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF5F6F5);
    final surface = isDark ? const Color(0xFF181818) : Colors.white;
    final border = isDark
        ? const Color(0xFF383838)
        : const Color(0xFFDCE4E0);
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      surface: surface,
    );
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: outline,
        enabledBorder: outline,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }
}
