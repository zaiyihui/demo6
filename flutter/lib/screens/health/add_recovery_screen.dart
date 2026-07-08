import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/surgery.dart';
import '../../models/recovery.dart';
import 'add_surgery_screen.dart';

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
            Text(
              '今日恢复状况',
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _levelButton(0, '优秀', Colors.green, isElderMode),
                const Spacer(),
                _levelButton(1, '良好', Colors.lightGreen, isElderMode),
                const Spacer(),
                _levelButton(2, '一般', Colors.yellow, isElderMode),
                const Spacer(),
                _levelButton(3, '较差', Colors.red, isElderMode),
              ],
            ),
            const SizedBox(height: 16),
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

  Widget _levelButton(int value, String label, Color color, bool isElderMode) {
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