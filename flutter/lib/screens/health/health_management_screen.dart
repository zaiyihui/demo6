import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../providers/mode_provider.dart';
import '../../models/surgery.dart';
import '../../models/recovery.dart';
import '../../widgets/risk_warning.dart';
import '../../utils/responsive_utils.dart';
import 'widgets/health_widgets.dart';
import 'surgery_detail_screen.dart';
import 'add_surgery_screen.dart';
import 'add_recovery_screen.dart';
import 'voice_record_screen.dart';

class HealthManagementScreen extends StatelessWidget {
  const HealthManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final surgeryProvider = context.watch<SurgeryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '健康管理',
          style: TextStyle(fontSize: isElderMode ? 22 : 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildQuickActions(context, isElderMode),
          const SizedBox(height: 24),
          _buildSectionTitle('手术记录', context),
          if (surgeryProvider.records.isEmpty)
            _buildEmptyState('暂无手术记录', '点击下方按钮添加', isElderMode)
          else
            ...surgeryProvider.records.map((record) => SurgeryRecordCard(
                  record: record,
                  onTap: () => _navigateToSurgeryDetail(context, record),
                )),
          _buildAddButton(
            '添加手术记录',
            () => _navigateToAddSurgery(context),
            isElderMode,
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('康复进度', context),
          _buildRecoverySection(context, isElderMode),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          RecoveryRiskWarning(isElderMode: isElderMode),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          MedicalDisclaimer(isElderMode: isElderMode),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.getCardPadding(context)),
        child: Column(
          children: [
            Text(
              '快捷操作',
              style: TextStyle(
                fontSize: ResponsiveUtils.getTitleSize(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: ResponsiveUtils.getSpacing(context)),
            ResponsiveUtils.adaptiveLayout(
              context: context,
              mobile: Row(
                children: [
                  QuickActionButton(
                    icon: Icons.camera_alt,
                    label: '拍照记录',
                    onTap: () => _showCaptureOptions(context),
                    isElderMode: isElderMode,
                  ),
                  const Spacer(),
                  QuickActionButton(
                    icon: Icons.mic,
                    label: '语音输入',
                    onTap: () => _showVoiceInput(context),
                    isElderMode: isElderMode,
                  ),
                  const Spacer(),
                  QuickActionButton(
                    icon: Icons.file_upload,
                    label: '上传文件',
                    onTap: () => _showFileUpload(context),
                    isElderMode: isElderMode,
                  ),
                ],
              ),
              tablet: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  QuickActionButton(
                    icon: Icons.camera_alt,
                    label: '拍照记录',
                    onTap: () => _showCaptureOptions(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.mic,
                    label: '语音输入',
                    onTap: () => _showVoiceInput(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.file_upload,
                    label: '上传文件',
                    onTap: () => _showFileUpload(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.health_and_safety,
                    label: '康复评估',
                    onTap: () => _navigateToAddRecovery(context),
                    isElderMode: isElderMode,
                  ),
                ],
              ),
              desktop: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  QuickActionButton(
                    icon: Icons.camera_alt,
                    label: '拍照记录',
                    onTap: () => _showCaptureOptions(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.mic,
                    label: '语音输入',
                    onTap: () => _showVoiceInput(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.file_upload,
                    label: '上传文件',
                    onTap: () => _showFileUpload(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.health_and_safety,
                    label: '康复评估',
                    onTap: () => _navigateToAddRecovery(context),
                    isElderMode: isElderMode,
                  ),
                  QuickActionButton(
                    icon: Icons.add_circle,
                    label: '添加手术',
                    onTap: () => _navigateToAddSurgery(context),
                    isElderMode: isElderMode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.getSpacing(context)),
      child: Text(
        title,
        style: TextStyle(
          fontSize: ResponsiveUtils.getTitleSize(context),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 32 : 24),
        child: Column(
          children: [
            Icon(
              Icons.folder_off,
              size: isElderMode ? 48 : 36,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(String label, VoidCallback onTap, bool isElderMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add),
            const SizedBox(width: 8),
            Text(label),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoverySection(BuildContext context, bool isElderMode) {
    final recoveryProvider = context.watch<RecoveryProvider>();

    if (recoveryProvider.progressList.isEmpty) {
      return _buildEmptyState('暂无康复记录', '添加手术记录后可记录康复进度', isElderMode);
    }

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  '康复时间线',
                  style: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTimeline(recoveryProvider.progressList, isElderMode),
              ],
            ),
          ),
        ),
        _buildAddButton(
          '记录康复进度',
          () => _navigateToAddRecovery(context),
          isElderMode,
        ),
      ],
    );
  }

  Widget _buildTimeline(List<RecoveryProgress> progresses, bool isElderMode) {
    final sorted = List.from(progresses)..sort((a, b) => b.recordDate.compareTo(a.recordDate));

    return Column(
      children: sorted.asMap().entries.map((entry) {
        final index = entry.key;
        final progress = entry.value;
        final isLast = index == sorted.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: progress.levelColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 32,
                    color: Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatDate(progress.recordDate),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: progress.levelColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          progress.levelName,
                          style: TextStyle(
                            fontSize: 12,
                            color: progress.levelColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (progress.notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        progress.notes,
                        style: TextStyle(
                          fontSize: isElderMode ? 14 : 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今天';
    } else if (diff.inDays == 1) {
      return '昨天';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${date.month}/${date.day}';
    }
  }

  void _navigateToSurgeryDetail(BuildContext context, SurgeryRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurgeryDetailScreen(record: record),
      ),
    );
  }

  void _navigateToAddSurgery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddSurgeryScreen(),
      ),
    );
  }

  void _navigateToAddRecovery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddRecoveryScreen(),
      ),
    );
  }

  void _showCaptureOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('拍照功能开发中')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('相册功能开发中')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: const Text('提取文字(OCR)'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('OCR功能开发中')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceInput(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const VoiceRecordScreen(),
      ),
    );
  }

  void _showFileUpload(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('文件上传功能开发中')),
    );
  }
}
