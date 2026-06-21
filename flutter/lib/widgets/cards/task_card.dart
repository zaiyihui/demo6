import 'package:flutter/material.dart';
import '../../models/task.dart';

/// 任务卡片
class TaskCard extends StatelessWidget {
  final List<Task> tasks;
  final List<Task>? completedTasks;
  final int? totalTasks;
  final Function(int) onComplete;
  final VoidCallback onTap;
  final bool isElderMode;

  const TaskCard({
    super.key,
    required this.tasks,
    this.completedTasks,
    this.totalTasks,
    required this.onComplete,
    required this.onTap,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 18.0 : 14.0;
    final completedCount = completedTasks?.length ?? 0;
    final total = totalTasks ?? (completedCount + tasks.length);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.checklist,
                  color: Theme.of(context).colorScheme.primary,
                  size: isElderMode ? 28 : 24,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '每日康复任务',
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isElderMode ? 12 : 8,
                    vertical: isElderMode ? 6 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$completedCount/$total',
                    style: TextStyle(
                      fontSize: isElderMode ? 16 : 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (tasks.isEmpty)
              Column(
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      completedCount == total ? '太棒了！今天任务已全部完成' : '暂无待完成任务',
                      style: TextStyle(
                        fontSize: fontSize,
                        color: Colors.grey[500],
                      ),
                    ),
                  ),
                  if (completedCount == total) ...[
                    const SizedBox(height: 12),
                    Center(
                      child: Icon(
                        Icons.celebration,
                        color: Colors.green,
                        size: isElderMode ? 48 : 36,
                      ),
                    ),
                  ],
                ],
              )
            else
              ...tasks.map((task) => _TaskItem(
                    task: task,
                    onComplete: () => onComplete(task.id),
                    onTap: onTap,
                    isElderMode: isElderMode,
                  )),
          ],
        ),
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final Task task;
  final VoidCallback onComplete;
  final VoidCallback onTap;
  final bool isElderMode;

  const _TaskItem({
    required this.task,
    required this.onComplete,
    required this.onTap,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 18.0 : 14.0;
    final iconSize = isElderMode ? 28.0 : 24.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: onComplete,
              child: Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: task.isOverdue ? Colors.red : Colors.grey[400]!,
                    width: 2,
                  ),
                ),
                child: task.isOverdue
                    ? const Icon(Icons.warning, color: Colors.red, size: 16)
                    : null,
              ),
            ),
            SizedBox(width: isElderMode ? 12 : 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (task.description.isNotEmpty)
                    Text(
                      task.description,
                      style: TextStyle(
                        fontSize: isElderMode ? 14 : 12,
                        color: Colors.grey[500],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (task.dueTime.isNotEmpty)
                    Text(
                      '截止时间: ${task.dueTime}',
                      style: TextStyle(
                        fontSize: isElderMode ? 14 : 12,
                        color: task.isOverdue ? Colors.red : Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),
            if (isElderMode)
              ElevatedButton(
                onPressed: onComplete,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(80, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('完成'),
              )
            else
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
                size: iconSize,
              ),
          ],
        ),
      ),
    );
  }
}
