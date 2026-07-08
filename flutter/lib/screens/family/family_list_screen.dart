import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/family_service.dart';
import '../../providers/mode_provider.dart';
import '../../models/family.dart';

/// 亲友列表页面
class FamilyListScreen extends StatefulWidget {
  const FamilyListScreen({super.key});

  @override
  State<FamilyListScreen> createState() => _FamilyListScreenState();
}

class _FamilyListScreenState extends State<FamilyListScreen> {
  final FamilyService _familyService = FamilyService();
  List<FamilyBinding> _familyMembers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _familyMembers = await _familyService.getList();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text('家人管理', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _familyMembers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.family_restroom_outlined,
                        size: isElderMode ? 100 : 80,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: isElderMode ? 24 : 16),
                      Text(
                        '暂无家人绑定',
                        style: TextStyle(
                          fontSize: isElderMode ? 22 : 18,
                          color: Colors.grey[500],
                        ),
                      ),
                      SizedBox(height: isElderMode ? 12 : 8),
                      Text(
                        '添加家人后可让家人查看您的康复数据',
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 14,
                          color: Colors.grey[400],
                        ),
                      ),
                      SizedBox(height: isElderMode ? 32 : 24),
                      ElevatedButton.icon(
                        onPressed: () => _showAddFamilyDialog(context, isElderMode),
                        icon: Icon(isElderMode ? Icons.add_circle : Icons.add, size: isElderMode ? 28 : 24),
                        label: Text('添加家人', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, isElderMode ? 64 : 48),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: EdgeInsets.all(isElderMode ? 20 : 16),
                    itemCount: _familyMembers.length,
                    itemBuilder: (context, index) {
                      final member = _familyMembers[index];
                      return _FamilyMemberItem(
                  member: member,
                  onRemove: () => _removeFamily(member.id),
                  onViewProgress: () => _viewFamilyProgress(member.familyId, member.familyUser?.nickname ?? '家人'),
                  isElderMode: isElderMode,
                );
                    },
                  ),
                ),
      floatingActionButton: _familyMembers.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showAddFamilyDialog(context, isElderMode),
              mini: false,
              elevation: isElderMode ? 8 : 6,
              child: Icon(Icons.add, size: isElderMode ? 36 : 24),
            )
          : null,
    );
  }

  void _showAddFamilyDialog(BuildContext context, bool isElderMode) {
    final phoneController = TextEditingController();
    String selectedRelation = '父母';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('添加家人', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              decoration: InputDecoration(
                labelText: '手机号',
                hintText: '请输入家人手机号',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
              ),
            ),
            SizedBox(height: isElderMode ? 20 : 16),
            StatefulBuilder(
              builder: (context, setStateDialog) {
                return DropdownButtonFormField<String>(
                  initialValue: selectedRelation,
                  decoration: InputDecoration(
                    labelText: '关系',
                    labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                  ),
                  items: const [
                    DropdownMenuItem(value: '父母', child: Text('父母')),
                    DropdownMenuItem(value: '子女', child: Text('子女')),
                    DropdownMenuItem(value: '配偶', child: Text('配偶')),
                    DropdownMenuItem(value: '其他', child: Text('其他')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setStateDialog(() => selectedRelation = value);
                    }
                  },
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          ElevatedButton(
            onPressed: () async {
              final phone = phoneController.text.trim();
              if (phone.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('请输入手机号', style: TextStyle(fontSize: isElderMode ? 16 : 14))),
                );
                return;
              }

              Navigator.pop(context);

              final success = await _familyService.add(phone, selectedRelation);

              if (!mounted) return;

              if (success) {
                await _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text('添加成功', style: TextStyle(fontSize: isElderMode ? 16 : 14))),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text('添加失败，请检查手机号是否正确', style: TextStyle(fontSize: isElderMode ? 16 : 14))),
                  );
                }
              }
            },
            child: Text('添加', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
          ),
        ],
      ),
    );
  }

  Future<void> _viewFamilyProgress(int familyId, String name) async {
    showDialog(
      context: context,
      builder: (context) => _FamilyProgressDialog(
        familyId: familyId,
        name: name,
      ),
    );
  }

  Future<void> _removeFamily(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('解除绑定'),
        content: const Text('确定要解除与该家人的绑定吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('解除'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _familyService.remove(id);
      if (success) {
        await _loadData();
      }
    }
  }
}

class _FamilyMemberItem extends StatelessWidget {
  final FamilyBinding member;
  final VoidCallback onRemove;
  final VoidCallback onViewProgress;
  final bool isElderMode;

  const _FamilyMemberItem({
    required this.member,
    required this.onRemove,
    required this.onViewProgress,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: isElderMode ? 40 : 28,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    _getNameInitial(member.familyUser?.nickname ?? '家'),
                    style: TextStyle(
                      fontSize: isElderMode ? 28 : 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.familyUser?.nickname ?? '家人',
                        style: TextStyle(
                          fontSize: isElderMode ? 22 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isElderMode ? 6 : 4),
                      Text(
                        member.relationName,
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: isElderMode ? 4 : 2),
                      Text(
                        member.familyUser?.phone ?? '',
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.remove_circle_outline, size: isElderMode ? 32 : 24),
                  color: Colors.red[400],
                  onPressed: onRemove,
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onViewProgress,
                icon: Icon(Icons.trending_up, size: isElderMode ? 24 : 20),
                label: Text('查看康复进度', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getNameInitial(String name) {
    if (name.isEmpty) return '家';
    return name.substring(0, 1);
  }
}

class _FamilyProgressDialog extends StatefulWidget {
  final int familyId;
  final String name;

  const _FamilyProgressDialog({
    required this.familyId,
    required this.name,
  });

  @override
  State<_FamilyProgressDialog> createState() => _FamilyProgressDialogState();
}

class _FamilyProgressDialogState extends State<_FamilyProgressDialog> {
  final FamilyService _familyService = FamilyService();
  Map<String, dynamic>? _progress;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    _progress = await _familyService.getFamilyProgress(widget.familyId);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Dialog(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.name}的康复进度',
              style: TextStyle(
                fontSize: isElderMode ? 22 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_progress == null)
              Text(
                '获取进度失败',
                style: TextStyle(fontSize: isElderMode ? 18 : 16),
              )
            else
              Column(
                children: [
                  SizedBox(
                    height: isElderMode ? 80 : 60,
                    child: Center(
                      child: Text(
                        '${(_progress!['progress_percentage'] as double?)?.toStringAsFixed(1) ?? 0}%',
                        style: TextStyle(
                          fontSize: isElderMode ? 48 : 36,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: isElderMode ? 16 : 12),
                  LinearProgressIndicator(
                    value: ((_progress?['progress_percentage'] as double?) ?? 0) / 100,
                    minHeight: isElderMode ? 16 : 12,
                    borderRadius: BorderRadius.circular(isElderMode ? 8 : 6),
                  ),
                  SizedBox(height: isElderMode ? 20 : 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            '已完成',
                            style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_progress!['completed_days'] ?? 0}天',
                            style: TextStyle(fontSize: isElderMode ? 24 : 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            '总天数',
                            style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_progress!['total_days'] ?? 0}天',
                            style: TextStyle(fontSize: isElderMode ? 24 : 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (_progress!['current_phase'] != null && _progress!['current_phase'] != '')
                    Padding(
                      padding: EdgeInsets.only(top: isElderMode ? 16 : 12),
                      child: Text(
                        '当前阶段：${_progress!['current_phase']}',
                        style: TextStyle(fontSize: isElderMode ? 18 : 16, color: Colors.grey[700]),
                      ),
                    ),
                ],
              ),
            SizedBox(height: isElderMode ? 24 : 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('关闭', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
