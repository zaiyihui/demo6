import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../utils/color_utils.dart';

class HomeStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isElderMode;

  const HomeStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: ColorUtils.withAlpha(color, 0.1),
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Column(
        children: [
          Icon(icon, size: isElderMode ? 32 : 24, color: color),
          SizedBox(height: isElderMode ? 8 : 6),
          Text(value, style: TextStyle(fontSize: isElderMode ? 20 : 16, fontWeight: FontWeight.bold, color: color)),
          SizedBox(height: isElderMode ? 4 : 2),
          Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}