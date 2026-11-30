import 'package:flutter/material.dart';

class FiltroChip extends StatelessWidget {
  const FiltroChip({
    required this.label,
    required this.color,
    required this.count,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final Color color;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      avatar: CircleAvatar(radius: 5, backgroundColor: color),
      label: Text('$label ($count)'),
      selected: selected,
      showCheckmark: false,
      backgroundColor: scheme.surface,
      selectedColor: color.withValues(alpha: 0.14),
      side: BorderSide(color: selected ? color : scheme.outline),
      labelStyle: TextStyle(
        color: scheme.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
