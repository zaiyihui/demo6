import 'package:flutter/material.dart';
import '../../models/progress.dart';

/// 康复进度卡片
class ProgressCard extends StatelessWidget {
  final RehabilitationProgress? progress;
  final bool isElderMode;

  const ProgressCard({
    super.key,
    this.progress,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 20.0 : 16.0;
    final progressValue = progress?.percentage ?? 0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: Theme.of(context).colorScheme.primary,
                  size: isElderMode ? 28 : 24,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '康复恢复进度',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 进度条
            ClipRRect(
              borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
              child: LinearProgressIndicator(
                value: progressValue / 100,
                minHeight: isElderMode ? 20 : 12,
                backgroundColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 12),

            // 进度文字
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${progress?.completedDays ?? 0}/${progress?.totalDays ?? 0}天',
                  style: TextStyle(
                    fontSize: fontSize,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '${progressValue.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),

            if (progress?.currentPhase != null && progress!.currentPhase.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isElderMode ? 16 : 12,
                  vertical: isElderMode ? 8 : 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Text(
                  '当前阶段: ${progress!.currentPhase}',
                  style: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
