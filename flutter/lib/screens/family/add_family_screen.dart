import 'package:flutter/material.dart';
import '../../config/theme.dart';

class AddFamilyScreen extends StatefulWidget {
  const AddFamilyScreen({super.key});

  @override
  State<AddFamilyScreen> createState() => _AddFamilyScreenState();
}

class _AddFamilyScreenState extends State<AddFamilyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  String _relationship = '子女';

  final List<String> _relationships = [
    '父母',
    '子女',
    '配偶',
    '兄弟姐妹',
    '其他',
  ];

  @override
  Widget build(BuildContext context) {
    final isElderMode = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('添加家人', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        backgroundColor: isElderMode ? AppColors.backgroundLight : Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 24 : 20),
          children: [
            Text('请输入家人信息', style: TextStyle(fontSize: isElderMode ? 18 : 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: '姓名',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入姓名';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: '手机号',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入手机号';
                }
                if (value.length != 11) {
                  return '请输入11位手机号';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('亲属关系', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: isElderMode ? 12 : 8,
              runSpacing: isElderMode ? 12 : 8,
              children: _relationships.map((relationship) {
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _relationship = relationship;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _relationship == relationship
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[100],
                    foregroundColor: _relationship == relationship
                        ? Colors.white
                        : Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: isElderMode ? 20 : 16,
                      vertical: isElderMode ? 12 : 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                    ),
                  ),
                  child: Text(relationship, style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              ),
            ),
            child: Text('添加', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              ),
            ),
              child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('添加家人成功')),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}