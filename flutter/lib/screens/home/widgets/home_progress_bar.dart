import 'package:flutter/material.dart';

class HomeProgressBar extends StatelessWidget {
  final int progress;
  final bool isElderMode;

  const HomeProgressBar({
    super.key,
    required this.progress,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Text('总体进度', style: TextStyle(fontSize: isElderMode ? 16 : 14, color: colorScheme.onSurfaceVariant)),
            const Spacer(),
            Text('$progress%', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: isElderMode ? 8 : 6),
        LinearProgressIndicator(
          value: progress / 100,
          backgroundColor: colorScheme.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
          minHeight: isElderMode ? 12 : 8,
        ),
      ],
    );
  }
}

class HomeProgressItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isElderMode;

  const HomeProgressItem({
    super.key,
    required this.label,
    required this.value,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: isElderMode ? 18 : 14, fontWeight: FontWeight.bold)),
        SizedBox(height: isElderMode ? 4 : 2),
        Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600])),
      ],
    );
  }
}