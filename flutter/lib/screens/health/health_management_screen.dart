import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../providers/mode_provider.dart';
import '../../models/surgery.dart';
import '../../models/recovery.dart';

/// 健康管理首页入口卡片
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
              // 最近康复进度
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
                  color: progress.levelColor.withValues(alpha: 0.2),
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

/// 健康管理主页面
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
          // 快速操作
          _buildQuickActions(context, isElderMode),
          const SizedBox(height: 24),

          // 手术记录
          _buildSectionTitle('手术记录', isElderMode),
          if (surgeryProvider.records.isEmpty)
            _buildEmptyState('暂无手术记录', '点击下方按钮添加', isElderMode)
          else
            ...surgeryProvider.records.map((record) => _SurgeryRecordCard(
                  record: record,
                  onTap: () => _navigateToSurgeryDetail(context, record),
                )),
          _buildAddButton(
            '添加手术记录',
            () => _navigateToAddSurgery(context),
            isElderMode,
          ),

          const SizedBox(height: 24),

          // 康复进度
          _buildSectionTitle('康复进度', isElderMode),
          _buildRecoverySection(context, isElderMode),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isElderMode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '快捷操作',
              style: TextStyle(
                fontSize: isElderMode ? 18 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _QuickActionButton(
                  icon: Icons.camera_alt,
                  label: '拍照记录',
                  onTap: () => _showCaptureOptions(context),
                  isElderMode: isElderMode,
                ),
                const Spacer(),
                _QuickActionButton(
                  icon: Icons.mic,
                  label: '语音输入',
                  onTap: () => _showVoiceInput(context),
                  isElderMode: isElderMode,
                ),
                const Spacer(),
                _QuickActionButton(
                  icon: Icons.file_upload,
                  label: '上传文件',
                  onTap: () => _showFileUpload(context),
                  isElderMode: isElderMode,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isElderMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isElderMode ? 18 : 16,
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
        // 康复时间线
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
            // 时间线标记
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
            // 内容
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
                          color: progress.levelColor.withOpacity(0.2),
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

/// 快捷操作按钮
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const _QuickActionButton({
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

/// 手术记录卡片
class _SurgeryRecordCard extends StatelessWidget {
  final SurgeryRecord record;
  final VoidCallback onTap;

  const _SurgeryRecordCard({
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    record.title,
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      record.typeName,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.local_hospital, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    record.hospital,
                    style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    '手术日期: ${record.surgeryDate.month}/${record.surgeryDate.day}/${record.surgeryDate.year}',
                    style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 手术详情页面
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
          // 手术基本信息
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow('手术类型', record.typeName, isElderMode),
                  _InfoRow('手术日期', '${record.surgeryDate.year}年${record.surgeryDate.month}月${record.surgeryDate.day}日',
                      isElderMode),
                  _InfoRow('医院', record.hospital, isElderMode),
                  _InfoRow('主治医生', record.doctor, isElderMode),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 手术描述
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

          // 相关文件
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

          // 康复计划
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

  Widget _InfoRow(String label, String value, bool isElderMode) {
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
        // 进度条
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

    if (confirm == true) {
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

/// 添加/编辑手术记录页面
class AddSurgeryScreen extends StatefulWidget {
  final SurgeryRecord? record;

  const AddSurgeryScreen({super.key, this.record});

  @override
  State<AddSurgeryScreen> createState() => _AddSurgeryScreenState();
}

class _AddSurgeryScreenState extends State<AddSurgeryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _doctorController = TextEditingController();
  final _descriptionController = TextEditingController();
  int _selectedType = 4;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.record != null) {
      _titleController.text = widget.record!.title;
      _selectedType = widget.record!.type.index;
      _selectedDate = widget.record!.surgeryDate;
      _hospitalController.text = widget.record!.hospital;
      _doctorController.text = widget.record!.doctor;
      _descriptionController.text = widget.record!.description;
    } else {
      _selectedDate = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final isEdit = widget.record != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? '编辑手术记录' : '添加手术记录',
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 手术名称
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: '手术名称',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入手术名称';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 手术类型
            DropdownButtonFormField<int>(
              initialValue: _selectedType,
              decoration: InputDecoration(
                labelText: '手术类型',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('心脏手术')),
                DropdownMenuItem(value: 1, child: Text('骨科手术')),
                DropdownMenuItem(value: 2, child: Text('神经外科')),
                DropdownMenuItem(value: 3, child: Text('普通外科')),
                DropdownMenuItem(value: 4, child: Text('其他手术')),
              ],
              onChanged: (value) {
                setState(() => _selectedType = value ?? 4);
              },
            ),
            const SizedBox(height: 16),

            // 手术日期
            TextFormField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: '手术日期',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              onTap: () => _selectDate(context),
              validator: (value) {
                if (_selectedDate == null) {
                  return '请选择手术日期';
                }
                return null;
              },
              controller: TextEditingController(
                text: _selectedDate != null
                    ? '${_selectedDate!.year}年${_selectedDate!.month}月${_selectedDate!.day}日'
                    : '',
              ),
            ),
            const SizedBox(height: 16),

            // 医院
            TextFormField(
              controller: _hospitalController,
              decoration: InputDecoration(
                labelText: '医院名称',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入医院名称';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 主治医生
            TextFormField(
              controller: _doctorController,
              decoration: InputDecoration(
                labelText: '主治医生',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 16),

            // 手术描述
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: '手术描述',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // 提交按钮
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
              ),
              child: Text(
                isEdit ? '保存修改' : '添加记录',
                style: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final surgeryProvider = context.read<SurgeryProvider>();
    final record = SurgeryRecord(
      id: widget.record?.id ?? 0,
      userId: 0,
      title: _titleController.text,
      type: SurgeryType.values[_selectedType],
      surgeryDate: _selectedDate!,
      hospital: _hospitalController.text,
      doctor: _doctorController.text,
      description: _descriptionController.text,
      documentUrls: widget.record?.documentUrls ?? [],
      createdAt: widget.record?.createdAt ?? DateTime.now(),
    );

    if (widget.record != null) {
      await surgeryProvider.updateRecord(widget.record!.id, record.toJson());
    } else {
      await surgeryProvider.addRecord(record);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.record != null ? '修改成功' : '添加成功')),
      );
    }
  }
}

/// 添加康复进度页面
class AddRecoveryScreen extends StatefulWidget {
  const AddRecoveryScreen({super.key});

  @override
  State<AddRecoveryScreen> createState() => _AddRecoveryScreenState();
}

class _AddRecoveryScreenState extends State<AddRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomsController = TextEditingController();
  final _activityController = TextEditingController();
  final _painController = TextEditingController();
  final _notesController = TextEditingController();
  int _selectedLevel = 2;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final surgeryProvider = context.watch<SurgeryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '记录康复进度',
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 选择手术记录
            if (surgeryProvider.records.isNotEmpty)
              DropdownButtonFormField<SurgeryRecord>(
                decoration: InputDecoration(
                  labelText: '关联手术',
                  labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                ),
                items: surgeryProvider.records
                    .map((record) => DropdownMenuItem(
                          value: record,
                          child: Text(record.title),
                        ))
                    .toList(),
                onChanged: (value) {},
                validator: (value) {
                  if (value == null) {
                    return '请选择关联的手术记录';
                  }
                  return null;
                },
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('暂无手术记录'),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddSurgeryScreen()),
                          );
                        },
                        child: const Text('先添加手术记录'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // 记录日期
            TextFormField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: '记录日期',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              onTap: () => _selectDate(context),
              controller: TextEditingController(
                text: _selectedDate != null
                    ? '${_selectedDate!.year}年${_selectedDate!.month}月${_selectedDate!.day}日'
                    : '',
              ),
            ),
            const SizedBox(height: 16),

            // 恢复等级
            Text(
              '今日恢复状况',
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _LevelButton(0, '优秀', Colors.green, isElderMode),
                const Spacer(),
                _LevelButton(1, '良好', Colors.lightGreen, isElderMode),
                const Spacer(),
                _LevelButton(2, '一般', Colors.yellow, isElderMode),
                const Spacer(),
                _LevelButton(3, '较差', Colors.red, isElderMode),
              ],
            ),
            const SizedBox(height: 16),

            // 症状描述
            TextFormField(
              controller: _symptomsController,
              decoration: InputDecoration(
                labelText: '今日症状',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                hintText: '描述今天的身体感受和症状',
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // 活动情况
            TextFormField(
              controller: _activityController,
              decoration: InputDecoration(
                labelText: '活动情况',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                hintText: '今天做了哪些康复活动',
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // 疼痛程度
            TextFormField(
              controller: _painController,
              decoration: InputDecoration(
                labelText: '疼痛程度',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                hintText: '0-10分',
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // 备注
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: '备注',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                hintText: '其他需要记录的内容',
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // 提交按钮
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
              ),
              child: Text(
                '保存记录',
                style: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _LevelButton(int value, String label, Color color, bool isElderMode) {
    return ElevatedButton(
      onPressed: () => setState(() => _selectedLevel = value),
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedLevel == value ? color : Colors.grey[200],
        foregroundColor: _selectedLevel == value ? Colors.white : Colors.black,
        minimumSize: Size(isElderMode ? 70 : 60, isElderMode ? 56 : 48),
      ),
      child: Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12)),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final recoveryProvider = context.read<RecoveryProvider>();
    final progress = RecoveryProgress(
      id: 0,
      userId: 0,
      surgeryId: 1,
      recordDate: _selectedDate!,
      level: RecoveryLevel.values[_selectedLevel],
      symptoms: _symptomsController.text,
      activity: _activityController.text,
      painLevel: _painController.text,
      notes: _notesController.text,
      createdAt: DateTime.now(),
    );

    await recoveryProvider.addProgress(progress);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('记录成功')),
      );
    }
  }
}

/// 康复计划页面
class RecoveryPlanScreen extends StatelessWidget {
  final int surgeryType;

  const RecoveryPlanScreen({super.key, required this.surgeryType});

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final recoveryProvider = context.read<RecoveryProvider>();
    final milestones = recoveryProvider.generateMilestones(surgeryType);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '康复计划',
          style: TextStyle(fontSize: isElderMode ? 22 : 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 计划概览
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                children: [
                  Text(
                    '个性化康复计划',
                    style: TextStyle(
                      fontSize: isElderMode ? 20 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('根据您的手术类型，我们为您制定了以下康复计划'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer),
                      const SizedBox(width: 8),
                      Text(
                        '预计恢复周期: ${milestones.last.daysAfterSurgery}天',
                        style: TextStyle(fontSize: isElderMode ? 16 : 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 里程碑列表
          ...milestones.asMap().entries.map((entry) {
            final milestone = entry.value;

            return Card(
              child: Padding(
                padding: EdgeInsets.all(isElderMode ? 20 : 16),
                child: Row(
                  children: [
                    // 序号/状态图标
                    Container(
                      width: isElderMode ? 40 : 32,
                      height: isElderMode ? 40 : 32,
                      decoration: BoxDecoration(
                        color: milestone.completed ? Colors.green : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        milestone.completed ? Icons.check : Icons.circle,
                        color: milestone.completed ? Colors.white : Colors.grey[600],
                        size: isElderMode ? 24 : 18,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // 内容
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                milestone.title,
                                style: TextStyle(
                                  fontSize: isElderMode ? 18 : 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '术后${milestone.daysAfterSurgery}天',
                                style: TextStyle(
                                  fontSize: isElderMode ? 14 : 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            milestone.description,
                            style: TextStyle(
                              fontSize: isElderMode ? 14 : 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// 语音录入页面
class VoiceRecordScreen extends StatefulWidget {
  const VoiceRecordScreen({super.key});

  @override
  State<VoiceRecordScreen> createState() => _VoiceRecordScreenState();
}

class _VoiceRecordScreenState extends State<VoiceRecordScreen> {
  bool _isRecording = false;
  String? _resultText;

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('语音输入'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 录音按钮
            GestureDetector(
              onTap: () {
                setState(() => _isRecording = !_isRecording);
                if (_isRecording) {
                  _startRecording();
                } else {
                  _stopRecording();
                }
              },
              child: Container(
                width: isElderMode ? 150 : 120,
                height: isElderMode ? 150 : 120,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red : Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isRecording ? Colors.red : Colors.green).withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  size: isElderMode ? 60 : 48,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _isRecording ? '正在录音...' : '点击开始录音',
              style: TextStyle(
                fontSize: isElderMode ? 22 : 18,
                color: Colors.grey[600],
              ),
            ),

            if (_resultText != null) ...[
              const SizedBox(height: 32),
              Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      '识别结果',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_resultText!),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _resultText != null
                  ? () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('语音记录已保存')),
                      );
                    }
                  : null,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _startRecording() {}

  void _stopRecording() {
    setState(() {
      _resultText = '今日身体状况良好，疼痛减轻，活动正常。';
    });
  }
}
