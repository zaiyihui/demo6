import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medical_provider.dart';
import '../../providers/mode_provider.dart';
import 'medical_detail_screen.dart';

/// 医嘱列表页面
class MedicalListScreen extends StatefulWidget {
  const MedicalListScreen({super.key});

  @override
  State<MedicalListScreen> createState() => _MedicalListScreenState();
}

class _MedicalListScreenState extends State<MedicalListScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<MedicalProvider>().loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    final medicalProvider = context.watch<MedicalProvider>();
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final records = medicalProvider.records;

    return Scaffold(
      appBar: AppBar(
        title: Text('医嘱记录', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      ),
      body: records.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: isElderMode ? 100 : 80,
                    color: Colors.grey[300],
                  ),
                  SizedBox(height: isElderMode ? 24 : 16),
                  Text(
                    '暂无医嘱记录',
                    style: TextStyle(
                      fontSize: isElderMode ? 22 : 18,
                      color: Colors.grey[500],
                    ),
                  ),
                  SizedBox(height: isElderMode ? 12 : 8),
                  Text(
                    '点击底部按钮上传医嘱',
                    style: TextStyle(
                      fontSize: isElderMode ? 16 : 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: EdgeInsets.all(isElderMode ? 20 : 16),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  return _MedicalRecordItem(
                    record: record,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MedicalDetailScreen(recordId: record.id),
                      ),
                    ),
                    onDelete: () => _deleteRecord(record.id),
                    isElderMode: isElderMode,
                  );
                },
              ),
            ),
    );
  }

  Future<void> _deleteRecord(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除确认'),
        content: const Text('确定要删除这条医嘱记录吗？'),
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

    if (confirm == true && mounted) {
      await context.read<MedicalProvider>().deleteRecord(id);
    }
  }
}

class _MedicalRecordItem extends StatelessWidget {
  final dynamic record;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isElderMode;

  const _MedicalRecordItem({
    required this.record,
    required this.onTap,
    required this.onDelete,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 12),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Row(
            children: [
              // 类型图标
              Container(
                width: isElderMode ? 64 : 48,
                height: isElderMode ? 64 : 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
                child: Icon(
                  _getTypeIcon(record.recordTypeName),
                  color: Theme.of(context).colorScheme.primary,
                  size: isElderMode ? 32 : 24,
                ),
              ),
              SizedBox(width: isElderMode ? 16 : 12),

              // 内容
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.recordTypeName,
                      style: TextStyle(
                        fontSize: isElderMode ? 20 : 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: isElderMode ? 6 : 4),
                    Text(
                      _formatDate(record.createdAt),
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: isElderMode ? 8 : 4),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isElderMode ? 12 : 8,
                            vertical: isElderMode ? 6 : 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(record.status)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(isElderMode ? 8 : 4),
                          ),
                          child: Text(
                            _getStatusText(record.status),
                            style: TextStyle(
                              fontSize: isElderMode ? 14 : 12,
                              color: _getStatusColor(record.status),
                            ),
                          ),
                        ),
                        if (record.rehabCycle > 0) ...[
                          SizedBox(width: isElderMode ? 12 : 8),
                          Text(
                            '康复周期: ${record.rehabCycle}天',
                            style: TextStyle(
                              fontSize: isElderMode ? 14 : 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // 删除按钮
              IconButton(
                icon: Icon(Icons.delete_outline, size: isElderMode ? 28 : 24),
                color: Colors.grey[400],
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case '图片':
        return Icons.image;
      case 'PDF':
        return Icons.picture_as_pdf;
      case '语音':
        return Icons.mic;
      default:
        return Icons.description;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return '待解析';
      case 'processing':
        return '解析中';
      case 'completed':
        return '已完成';
      default:
        return '未知';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
