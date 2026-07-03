import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/task.dart';

/// 添加/编辑任务页面
class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late DateTime _deadline;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      _deadline = widget.task!.deadline;
    } else {
      _deadline = DateTime.now().add(const Duration(hours: 1));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑任务' : '添加任务', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 24 : 16),
          children: [
            // 任务标题
            TextFormField(
              controller: _titleController,
              style: TextStyle(fontSize: isElderMode ? 20 : 16),
              decoration: InputDecoration(
                labelText: '任务标题',
                hintText: '如：做康复体操',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入任务标题';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 任务描述
            TextFormField(
              controller: _descriptionController,
              style: TextStyle(fontSize: isElderMode ? 20 : 16),
              decoration: InputDecoration(
                labelText: '任务描述（可选）',
                hintText: '详细说明...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              maxLines: 3,
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 截止时间
            _buildDeadlinePicker(isElderMode),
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

  Widget _buildDeadlinePicker(bool isElderMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '截止时间',
          style: TextStyle(fontSize: isElderMode ? 18 : 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: isElderMode ? 12 : 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectDate,
                icon: Icon(Icons.calendar_today, size: isElderMode ? 24 : 20),
                label: Text(
                  '${_deadline.year}-${_deadline.month.toString().padLeft(2, '0')}-${_deadline.day.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: isElderMode ? 18 : 14),
                ),
              ),
            ),
            SizedBox(width: isElderMode ? 16 : 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectTime,
                icon: Icon(Icons.access_time, size: isElderMode ? 24 : 20),
                label: Text(
                  '${_deadline.hour.toString().padLeft(2, '0')}:${_deadline.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: isElderMode ? 18 : 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _deadline = DateTime(
          date.year,
          date.month,
          date.day,
          _deadline.hour,
          _deadline.minute,
        );
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time != null) {
      setState(() {
        _deadline = DateTime(
          _deadline.year,
          _deadline.month,
          _deadline.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final isEditing = widget.task != null;
    final taskProvider = context.read<TaskProvider>();

    if (isEditing) {
      final success = await taskProvider.updateTask(
        widget.task!.id,
        {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'deadline': _deadline.toIso8601String(),
        },
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('保存失败')),
          );
        }
      }
    } else {
      final task = Task(
        id: 0,
        userId: 0,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        deadline: _deadline,
        status: TaskStatus.pending,
        isOverdue: false,
      );

      final id = await taskProvider.addTask(task);

      if (mounted) {
        if (id != null) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('添加失败')),
          );
        }
      }
    }
  }
}