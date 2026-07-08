import 'package:flutter/material.dart';

class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, size: isElderMode ? 40 : 32),
          onPressed: onTap,
          color: Theme.of(context).primaryColor,
        ),
        Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12)),
      ],
    );
  }
}