import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final bool isElderMode;
  final Widget? icon;
  final String? subtitle;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    this.isElderMode = false,
    this.icon,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          children: [
            if (icon != null) ...[
              icon!,
              SizedBox(height: isElderMode ? 8 : 6),
            ],
            Text(
              value,
              style: TextStyle(
                fontSize: isElderMode ? 42 : 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: isElderMode ? 8 : 6),
            Text(
              title,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                color: Colors.grey[600],
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: isElderMode ? 4 : 2),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: isElderMode ? 14 : 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StatsGrid extends StatelessWidget {
  final List<StatsCard> cards;
  final int crossAxisCount;
  final bool isElderMode;

  const StatsGrid({
    super.key,
    required this.cards,
    this.crossAxisCount = 2,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: isElderMode ? 16 : 12,
      mainAxisSpacing: isElderMode ? 16 : 12,
      children: cards,
    );
  }
}