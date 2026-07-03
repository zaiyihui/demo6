import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/medication_provider.dart';
import '../../models/medication.dart';

/// 常用药物列表
const List<Map<String, dynamic>> commonMedications = [
  {'name': '阿司匹林', 'dosage': '100mg', 'usage': '口服'},
  {'name': '布洛芬', 'dosage': '200mg', 'usage': '口服'},
  {'name': '头孢', 'dosage': '250mg', 'usage': '口服'},
  {'name': '维生素C', 'dosage': '100mg', 'usage': '口服'},
  {'name': '钙片', 'dosage': '500mg', 'usage': '口服'},
  {'name': '眼药水', 'dosage': '5ml', 'usage': '滴眼'},
  {'name': '创可贴', 'dosage': '1片', 'usage': '外用'},
];

/// 常用剂量快捷选择
const List<String> commonDosages = ['25mg', '50mg', '100mg', '200mg', '500mg', '1片', '5ml'];

/// 常用频率快捷选择
const List<String> commonFrequencies = ['每日一次', '每日两次', '每日三次', '早晚各一次', '必要时'];

/// 快速添加药物页面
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
  TreatmentPhase _treatmentPhase = TreatmentPhase.postoperative;
  final List<TimeOfDay> _reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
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
      _treatmentPhase = widget.medication!.treatmentPhase;
      _startDate = widget.medication!.startDate;
      _endDate = widget.medication!.endDate;
      _reminderTimes.clear();
      for (final t in widget.medication!.reminderTimes) {
        final parts = t.split(':');
        if (parts.length == 2) {
          _reminderTimes.add(TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 8,
            minute: int.tryParse(parts[1]) ?? 0,
          ));
        }
      }
      if (_reminderTimes.isEmpty) {
        _reminderTimes.add(const TimeOfDay(hour: 8, minute: 0));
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
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑药品' : '添加药品', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 24 : 16),
          children: [
            // 常用药物快捷选择
            if (!isEditing) ...[
              _buildSectionTitle('快速选择（可选）', isElderMode),
              SizedBox(height: isElderMode ? 12 : 8),
              SizedBox(
                height: isElderMode ? 48 : 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: commonMedications.length,
                  itemBuilder: (context, index) {
                    final med = commonMedications[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(med['name'], style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                        onPressed: () => _selectCommonMedication(med),
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),
            ],

            // 药品名称
            _buildSectionTitle('药品名称 *', isElderMode),
            TextFormField(
              controller: _nameController,
              style: TextStyle(fontSize: isElderMode ? 20 : 16),
              decoration: InputDecoration(
                hintText: '请输入药品名称',
                hintStyle: TextStyle(fontSize: isElderMode ? 18 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入药品名称';
                }
                return null;
              },
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 剂量
            _buildSectionTitle('剂量', isElderMode),
            TextFormField(
              controller: _dosageController,
              style: TextStyle(fontSize: isElderMode ? 20 : 16),
              decoration: InputDecoration(
                hintText: '如：100mg',
                hintStyle: TextStyle(fontSize: isElderMode ? 18 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            // 常用剂量快捷选择
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: commonDosages.map((dosage) {
                return ChoiceChip(
                  label: Text(dosage, style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  selected: _dosageController.text == dosage,
                  onSelected: (selected) {
                    setState(() {
                      _dosageController.text = selected ? dosage : '';
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 使用方式
            _buildSectionTitle('使用方式', isElderMode),
            SegmentedButton<MedicationUsageType>(
              segments: const [
                ButtonSegment(value: MedicationUsageType.oral, label: Text('口服')),
                ButtonSegment(value: MedicationUsageType.earDrops, label: Text('滴耳')),
                ButtonSegment(value: MedicationUsageType.topical, label: Text('外用')),
              ],
              selected: {_usageType},
              onSelectionChanged: (Set<MedicationUsageType> selection) {
                setState(() => _usageType = selection.first);
              },
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 服用频率
            _buildSectionTitle('服用频率', isElderMode),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: commonFrequencies.map((freq) {
                return ChoiceChip(
                  label: Text(freq, style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  selected: _frequencyController.text == freq,
                  onSelected: (selected) {
                    setState(() {
                      _frequencyController.text = selected ? freq : '';
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            TextFormField(
              controller: _frequencyController,
              style: TextStyle(fontSize: isElderMode ? 20 : 16),
              decoration: InputDecoration(
                hintText: '自定义频率...',
                hintStyle: TextStyle(fontSize: isElderMode ? 18 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 治疗阶段
            _buildSectionTitle('治疗阶段', isElderMode),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TreatmentPhase.values.map((phase) {
                return ChoiceChip(
                  label: Text(phase.name, style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  selected: _treatmentPhase == phase,
                  onSelected: (selected) {
                    setState(() {
                      _treatmentPhase = phase;
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 提醒时间
            _buildSectionTitle('提醒时间', isElderMode),
            SizedBox(height: isElderMode ? 12 : 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._reminderTimes.asMap().entries.map((entry) {
                  return Chip(
                    label: Text(
                      entry.value.format(context),
                      style: TextStyle(fontSize: isElderMode ? 16 : 14),
                    ),
                    onDeleted: _reminderTimes.length > 1
                        ? () {
                            setState(() => _reminderTimes.removeAt(entry.key));
                          }
                        : null,
                  );
                }),
                ActionChip(
                  avatar: Icon(Icons.add, size: isElderMode ? 24 : 20),
                  label: Text('添加时间', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  onPressed: _addReminderTime,
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 32 : 24),

            // 保存按钮
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
              ),
              child: Text(isEditing ? '保存' : '添加', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isElderMode) {
    return Text(
      title,
      style: TextStyle(
        fontSize: isElderMode ? 18 : 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _selectCommonMedication(Map<String, dynamic> med) {
    setState(() {
      _nameController.text = med['name'];
      _dosageController.text = med['dosage'];
      _usageType = _getUsageType(med['usage']);
    });
  }

  MedicationUsageType _getUsageType(String usage) {
    switch (usage) {
      case '滴耳':
        return MedicationUsageType.earDrops;
      case '外用':
        return MedicationUsageType.topical;
      default:
        return MedicationUsageType.oral;
    }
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
      treatmentPhase: _treatmentPhase,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEditing ? '药品已更新' : '药品已添加')),
      );
    }
  }
}
