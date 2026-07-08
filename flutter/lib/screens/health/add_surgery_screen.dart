import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/surgery_provider.dart';
import '../../models/surgery.dart';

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
            TextFormField(
              controller: _doctorController,
              decoration: InputDecoration(
                labelText: '主治医生',
                labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 16),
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