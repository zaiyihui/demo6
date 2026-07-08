
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/surgery_provider.dart';
import '../../../providers/recovery_provider.dart';
import '../../../providers/mode_provider.dart';
import '../../../models/recovery.dart';
import '../../../utils/color_utils.dart';

class HealthManagementCard extends StatelessWidget {
  final VoidCallback onTap;

  const HealthManagementCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final surgeryProvider = context.watch<SurgeryProvider>();
    final recoveryProvider = context.watch<RecoveryProvider>();
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 24 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isElderMode ? 12 : 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.health_and_safety,
                      color: Theme.of(context).colorScheme.primary,
                      size: isElderMode ? 32 : 24,
                    ),
                  ),
                  SizedBox(width: isElderMode ? 16 : 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '健康管理',
                        style: TextStyle(
                          fontSize: isElderMode ? 20 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${surgeryProvider.records.length} 条手术记录',
                        style: TextStyle(
                          fontSize: isElderMode ? 14 : 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
              const SizedBox(height: 16),
              if (recoveryProvider.progressList.isNotEmpty)
                _buildProgressPreview(recoveryProvider.progressList.first, isElderMode),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressPreview(RecoveryProgress progress, bool isElderMode) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '最近康复评估',
                style: TextStyle(fontSize: isElderMode ? 16 : 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ColorUtils.withAlpha(progress.levelColor, 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  progress.levelName,
                  style: TextStyle(
                    color: progress.levelColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            progress.notes.isNotEmpty ? progress.notes : '暂无备注',
            style: TextStyle(
              fontSize: isElderMode ? 14 : 12,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}