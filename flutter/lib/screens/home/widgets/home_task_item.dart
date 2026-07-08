import 'package:flutter/material.dart';
import '../../../providers/task_provider.dart';

class HomeTaskItem extends StatelessWidget {
  final int taskId;
  final String title;
  final String time;
  final bool isCompleted;
  final bool isElderMode;
  final TaskProvider taskProvider;

  const HomeTaskItem({
    super.key,
    required this.taskId,
    required this.title,
    required this.time,
    required this.isCompleted,
    required this.isElderMode,
    required this.taskProvider,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '任务：$title，状态：${isCompleted ? '已完成' : '未完成'}，截止时间：$time',
      hint: '点击复选框完成任务',
      checked: isCompleted,
      onTapHint: '完成任务',
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
        child: Row(
          children: [
            Semantics(
              label: isCompleted ? '已完成复选框' : '未完成复选框',
              checked: isCompleted,
              child: Checkbox(
                value: isCompleted,
                onChanged: (val) async {
                  if (val != null && val) {
                    await taskProvider.completeTask(taskId);
                  }
                },
                activeColor: colorScheme.primary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: isElderMode ? 18 : 14,
                          decoration: isCompleted ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 2),
                  Text(time, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}