import 'package:flutter/material.dart';
import '../../models/medication.dart';

/// 用药卡片
class MedicationCard extends StatelessWidget {
  final List<Medication> medications;
  final int completedCount;
  final int totalCount;
  final Function(int) onTake;
  final bool isElderMode;

  const MedicationCard({
    super.key,
    required this.medications,
    required this.completedCount,
    required this.totalCount,
    required this.onTake,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 18.0 : 14.0;
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.medication,
                  color: Theme.of(context).colorScheme.primary,
                  size: isElderMode ? 28 : 24,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '今日用药',
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$completedCount/$totalCount',
                  style: TextStyle(
                    fontSize: fontSize,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 进度条
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: isElderMode ? 12 : 8,
                backgroundColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 16),

            if (medications.isEmpty)
              Text(
                '暂无用药计划',
                style: TextStyle(
                  fontSize: fontSize,
                  color: Colors.grey[500],
                ),
              )
            else
              ...medications.take(3).map((med) => _MedicationItem(
                    medication: med,
                    onTake: () => onTake(med.id),
                    isElderMode: isElderMode,
                  )),
          ],
        ),
      ),
    );
  }
}

class _MedicationItem extends StatelessWidget {
  final Medication medication;
  final VoidCallback onTake;
  final bool isElderMode;

  const _MedicationItem({
    required this.medication,
    required this.onTake,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 18.0 : 14.0;
    final iconSize = isElderMode ? 28.0 : 24.0;

    return Padding(
      padding: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
      child: Row(
        children: [
          Icon(
            _getMedicationIcon(medication.usageType),
            size: iconSize,
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: isElderMode ? 12 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication.name,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${medication.dosage} · ${medication.frequency}',
                  style: TextStyle(
                    fontSize: isElderMode ? 14 : 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          if (medication.hasVideo)
            IconButton(
              icon: const Icon(Icons.play_circle_outline),
              iconSize: iconSize,
              onPressed: () => _showVideo(context),
              tooltip: '使用视频',
            ),
          if (isElderMode)
            ElevatedButton(
              onPressed: onTake,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('服用'),
            )
          else
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              iconSize: iconSize,
              onPressed: onTake,
              tooltip: '标记服用',
            ),
        ],
      ),
    );
  }

  IconData _getMedicationIcon(MedicationUsageType type) {
    switch (type) {
      case MedicationUsageType.oral:
        return Icons.medication;
      case MedicationUsageType.earDrops:
        return Icons.hearing;
      case MedicationUsageType.topical:
        return Icons.handyman;
      case MedicationUsageType.eyeDrops:
        return Icons.remove_red_eye;
    }
  }

  void _showVideo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('视频功能开发中')),
    );
  }
}
