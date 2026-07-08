import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/surgery.dart';
import 'add_surgery_screen.dart';
import 'recovery_plan_screen.dart';

class SurgeryDetailScreen extends StatelessWidget {
  final SurgeryRecord record;

  const SurgeryDetailScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          record.title,
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editSurgery(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteSurgery(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('手术类型', record.typeName, isElderMode),
                  _infoRow('手术日期', '${record.surgeryDate.year}年${record.surgeryDate.month}月${record.surgeryDate.day}日', isElderMode),
                  _infoRow('医院', record.hospital, isElderMode),
                  _infoRow('主治医生', record.doctor, isElderMode),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '手术描述',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    record.description.isNotEmpty ? record.description : '暂无描述',
                    style: TextStyle(fontSize: isElderMode ? 16 : 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '相关文件',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (record.documentUrls.isEmpty)
                    Text('暂无文件', style: TextStyle(color: Colors.grey[600]))
                  else
                    ...record.documentUrls.map((url) => ListTile(
                          leading: const Icon(Icons.file_present),
                          title: Text(url.split('/').last),
                          onTap: () {},
                        )),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _uploadFile(context),
                    child: const Text('上传文件'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '康复计划',
                        style: TextStyle(
                          fontSize: isElderMode ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => _viewRecoveryPlan(context),
                        child: const Text('查看详情'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildMilestonePreview(context, record.type.index),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, bool isElderMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: isElderMode ? 100 : 80,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: isElderMode ? 16 : 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestonePreview(BuildContext context, int surgeryType) {
    final recoveryProvider = context.read<RecoveryProvider>();
    final milestones = recoveryProvider.generateMilestones(surgeryType);
    final completedCount = milestones.where((m) => m.completed).length;

    return Column(
      children: [
        LinearProgressIndicator(
          value: completedCount / milestones.length,
          backgroundColor: Colors.grey[200],
          valueColor: const AlwaysStoppedAnimation(Colors.green),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('已完成 $completedCount/${milestones.length} 个关键节点'),
            const Spacer(),
            Text('${(completedCount / milestones.length * 100).round()}%'),
          ],
        ),
      ],
    );
  }

  void _editSurgery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddSurgeryScreen(record: record),
      ),
    );
  }

  Future<void> _deleteSurgery(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条手术记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<SurgeryProvider>().deleteRecord(record.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('删除成功')),
        );
      }
    }
  }

  void _uploadFile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('文件上传功能开发中')),
    );
  }

  void _viewRecoveryPlan(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecoveryPlanScreen(surgeryType: record.type.index),
      ),
    );
  }
}