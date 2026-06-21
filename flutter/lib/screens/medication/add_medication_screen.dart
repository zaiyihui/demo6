import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medication_provider.dart';
import '../../models/medication.dart';

/// 添加/编辑药品页面
class AddMedicationScreen extends StatefulWidget {
  final Medication? medication;

  const AddMedicationScreen({super.key, this.medication});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _frequencyController = TextEditingController();

  MedicationUsageType _usageType = MedicationUsageType.oral;
  List<TimeOfDay> _reminderTimes = [];
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));

  bool get isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    if (widget.medication != null) {
      _nameController.text = widget.medication!.name;
      _dosageController.text = widget.medication!.dosage;
      _frequencyController.text = widget.medication!.frequency;
      _usageType = widget.medication!.usageType;
      _startDate = widget.medication!.startDate;
      _endDate = widget.medication!.endDate;
      // 解析reminderTimes
      for (final t in widget.medication!.reminderTimes) {
        final parts = t.split(':');
        if (parts.length == 2) {
          _reminderTimes.add(TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 8,
            minute: int.tryParse(parts[1]) ?? 0,
          ));
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑药品' : '添加药品'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 药品名称
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '药品名称',
                hintText: '如：阿司匹林',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入药品名称';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 剂量
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: '剂量',
                hintText: '如：100mg',
              ),
            ),
            const SizedBox(height: 16),

            // 使用方式
            DropdownButtonFormField<MedicationUsageType>(
              initialValue: _usageType,
              decoration: const InputDecoration(
                labelText: '使用方式',
              ),
              items: const [
                DropdownMenuItem(
                  value: MedicationUsageType.oral,
                  child: Text('口服'),
                ),
                DropdownMenuItem(
                  value: MedicationUsageType.earDrops,
                  child: Text('滴耳'),
                ),
                DropdownMenuItem(
                  value: MedicationUsageType.topical,
                  child: Text('外用'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _usageType = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // 服用频率
            TextFormField(
              controller: _frequencyController,
              decoration: const InputDecoration(
                labelText: '服用频率',
                hintText: '如：每日一次',
              ),
            ),
            const SizedBox(height: 16),

            // 提醒时间
            _buildReminderTimes(),
            const SizedBox(height: 16),

            // 日期范围
            _buildDateRange(),
            const SizedBox(height: 32),

            // 保存按钮
            ElevatedButton(
              onPressed: _save,
              child: Text(isEditing ? '保存' : '添加'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderTimes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '提醒时间',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            TextButton.icon(
              onPressed: _addReminderTime,
              icon: const Icon(Icons.add),
              label: const Text('添加'),
            ),
          ],
        ),
        if (_reminderTimes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '暂无提醒时间',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _reminderTimes.asMap().entries.map((entry) {
              final index = entry.key;
              final time = entry.value;
              return Chip(
                label: Text(time.format(context)),
                onDeleted: () {
                  setState(() {
                    _reminderTimes.removeAt(index);
                  });
                },
              );
            }).toList(),
          ),
      ],
    );
  }

  Future<void> _addReminderTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _reminderTimes.add(time);
      });
    }
  }

  Widget _buildDateRange() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '服药周期',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _selectDate(true),
                child: Text('开始: ${_formatDate(_startDate)}'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _selectDate(false),
                child: Text('结束: ${_formatDate(_endDate)}'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      setState(() {
        if (isStart) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final medication = Medication(
      id: widget.medication?.id ?? 0,
      userId: widget.medication?.userId ?? 0,
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      usageType: _usageType,
      frequency: _frequencyController.text.trim(),
      reminderTimes: _reminderTimes
          .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
          .toList(),
      videoUrl: widget.medication?.videoUrl,
      hasVideo: widget.medication?.hasVideo ?? false,
      startDate: _startDate,
      endDate: _endDate,
    );

    final provider = context.read<MedicationProvider>();

    bool success;
    if (isEditing) {
      success = await provider.updateMedication(
        widget.medication!.id,
        medication.toJson(),
      );
    } else {
      final id = await provider.addMedication(medication);
      success = id != null;
    }

    if (success && mounted) {
      Navigator.pop(context);
    }
  }
}
