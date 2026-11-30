import 'package:flutter/material.dart';

import '../controllers/sistema_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({required this.controller, super.key});

  final SistemaController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isDark = controller.themeMode == ThemeMode.dark;
        return IconButton(
          tooltip: isDark ? 'Ativar modo claro' : 'Ativar modo escuro',
          onPressed: controller.alternarTema,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        );
      },
    );
  }
}
