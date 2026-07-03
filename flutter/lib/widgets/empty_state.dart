import 'package:flutter/material.dart';
import '../config/theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionText;
  final VoidCallback? onAction;
  final bool isElderMode;

  const EmptyStateWidget({
    super.key,
    this.icon = Icons.list_alt_outlined,
    required this.title,
    required this.description,
    this.actionText,
    this.onAction,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 32 : 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isElderMode ? 160 : 120,
              height: isElderMode ? 160 : 120,
              decoration: BoxDecoration(
                color: _withAlpha(AppColors.primaryGreenLight, 0.3),
                borderRadius: BorderRadius.circular(isElderMode ? 32 : 24),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: isElderMode ? 64 : 48,
                  color: AppColors.textHint,
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            Text(
              title,
              style: TextStyle(
                fontSize: isElderMode ? 24 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(
              description,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                color: AppColors.textHint,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onAction != null) ...[
              SizedBox(height: isElderMode ? 24 : 16),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isElderMode ? 32 : 24,
                    vertical: isElderMode ? 16 : 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                  ),
                ),
                child: Text(
                  actionText!,
                  style: TextStyle(fontSize: isElderMode ? 18 : 16),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Color _withAlpha(Color color, double alpha) {
    return Color.fromRGBO(color.red, color.green, color.blue, alpha);
  }
}

class TaskEmptyState extends StatelessWidget {
  final bool isElderMode;
  final VoidCallback onAddTask;

  const TaskEmptyState({
    super.key,
    required this.isElderMode,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.check_circle_outline,
      title: '暂无任务',
      description: '今日还没有任务安排，点击下方按钮添加新任务吧！',
      actionText: '添加任务',
      onAction: onAddTask,
      isElderMode: isElderMode,
    );
  }
}

class MedicationEmptyState extends StatelessWidget {
  final bool isElderMode;
  final VoidCallback onAddMedication;

  const MedicationEmptyState({
    super.key,
    required this.isElderMode,
    required this.onAddMedication,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.medication_outlined,
      title: '暂无用药记录',
      description: '还没有添加用药信息，点击下方按钮添加您的用药计划！',
      actionText: '添加用药',
      onAction: onAddMedication,
      isElderMode: isElderMode,
    );
  }
}

class SymptomEmptyState extends StatelessWidget {
  final bool isElderMode;
  final VoidCallback onAddSymptom;

  const SymptomEmptyState({
    super.key,
    required this.isElderMode,
    required this.onAddSymptom,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.favorite_outline,
      title: '暂无症状记录',
      description: '保持记录症状有助于更好地了解康复情况，点击添加记录！',
      actionText: '记录症状',
      onAction: onAddSymptom,
      isElderMode: isElderMode,
    );
  }
}

class ReportEmptyState extends StatelessWidget {
  final bool isElderMode;
  final VoidCallback? onUploadReport;

  const ReportEmptyState({
    super.key,
    required this.isElderMode,
    this.onUploadReport,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.description_outlined,
      title: '暂无医疗报告',
      description: '上传医疗报告有助于更精准地进行康复指导！',
      actionText: onUploadReport != null ? '上传报告' : null,
      onAction: onUploadReport,
      isElderMode: isElderMode,
    );
  }
}

class ProgressEmptyState extends StatelessWidget {
  final bool isElderMode;

  const ProgressEmptyState({
    super.key,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.trending_up_outlined,
      title: '暂无康复进度',
      description: '随着时间推移，您的康复进度将在这里显示！',
      isElderMode: isElderMode,
    );
  }
}