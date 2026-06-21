import 'package:flutter/material.dart';
import '../../services/family_service.dart';

/// 亲友列表页面
class FamilyListScreen extends StatefulWidget {
  const FamilyListScreen({super.key});

  @override
  State<FamilyListScreen> createState() => _FamilyListScreenState();
}

class _FamilyListScreenState extends State<FamilyListScreen> {
  final FamilyService _familyService = FamilyService();
  List<dynamic> _familyMembers = [];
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('家人管理'),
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
                        size: 80,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '暂无家人绑定',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '添加家人后可让家人查看您的康复数据',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _showAddFamilyDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('添加家人'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _familyMembers.length,
                    itemBuilder: (context, index) {
                      final member = _familyMembers[index];
                      return _FamilyMemberItem(
                        member: member,
                        onRemove: () => _removeFamily(member.id),
                      );
                    },
                  ),
                ),
      floatingActionButton: _familyMembers.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _showAddFamilyDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showAddFamilyDialog(BuildContext context) {
    final phoneController = TextEditingController();
    String selectedRelation = '父母';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加家人'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: '手机号',
                hintText: '请输入家人手机号',
              ),
            ),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setStateDialog) {
                return DropdownButtonFormField<String>(
                  initialValue: selectedRelation,
                  decoration: const InputDecoration(
                    labelText: '关系',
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
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              final phone = phoneController.text.trim();
              if (phone.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请输入手机号')),
                );
                return;
              }

              final success = await _familyService.add(phone, selectedRelation);
              Navigator.pop(context);

              if (success) {
                await _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('添加成功')),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('添加失败，请检查手机号是否正确')),
                  );
                }
              }
            },
            child: const Text('添加'),
          ),
        ],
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
  final dynamic member;
  final VoidCallback onRemove;

  const _FamilyMemberItem({
    required this.member,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                _getNameInitial(member.familyUser?.nickname ?? '家'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.familyUser?.nickname ?? '家人',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.relationName,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.familyUser?.phone ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              color: Colors.red[400],
              onPressed: onRemove,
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
