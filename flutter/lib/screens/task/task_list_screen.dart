import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/mode_provider.dart';
import '../../models/task.dart';
import 'add_task_screen.dart';

/// 任务列表页面
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await context.read<TaskProvider>().loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text('每日任务', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: TextStyle(fontSize: isElderMode ? 18 : 14),
          unselectedLabelStyle: TextStyle(fontSize: isElderMode ? 16 : 12),
          tabs: const [
            Tab(text: '待完成'),
            Tab(text: '已完成'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _TaskList(
            tasks: taskProvider.pendingTasks,
            emptyMessage: '暂无待完成任务',
            onComplete: (id) => taskProvider.completeTask(id),
            onDelete: (id) => _deleteTask(id),
            isElderMode: isElderMode,
          ),
          _TaskList(
            tasks: taskProvider.completedTasks,
            emptyMessage: '暂无已完成任务',
            onComplete: null,
            onDelete: (id) => _deleteTask(id),
            isElderMode: isElderMode,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(context),
        mini: false,
        elevation: isElderMode ? 8 : 6,
        child: Icon(Icons.add, size: isElderMode ? 36 : 24),
      ),
    );
  }

  void _addTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
  }

  Future<void> _deleteTask(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除确认'),
        content: const Text('确定要删除这个任务吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<TaskProvider>().deleteTask(id);
    }
  }
}

class _TaskList extends StatelessWidget {
  final List<Task> tasks;
  final String emptyMessage;
  final Function(int)? onComplete;
  final Function(int) onDelete;
  final bool isElderMode;

  const _TaskList({
    required this.tasks,
    required this.emptyMessage,
    this.onComplete,
    required this.onDelete,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.checklist_outlined,
              size: isElderMode ? 100 : 80,
              color: Colors.grey[300],
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: isElderMode ? 22 : 18,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<TaskProvider>().loadTasks(),
      child: ListView.builder(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _TaskListItem(
            task: task,
            onComplete: onComplete != null ? () => onComplete!(task.id) : null,
            onDelete: () => onDelete(task.id),
            isElderMode: isElderMode,
          );
        },
      ),
    );
  }
}

class _TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onComplete;
  final VoidCallback onDelete;
  final bool isElderMode;

  const _TaskListItem({
    required this.task,
    this.onComplete,
    required this.onDelete,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status == TaskStatus.completed;

    return Card(
      margin: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
      color: task.isOverdue ? const Color(0xFFFFEBEE) : Colors.white,
      borderOnForeground: task.isOverdue,
      child: InkWell(
        onTap: () => _showTaskDetail(context),
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 12),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Column(
            children: [
              if (task.isOverdue)
                Padding(
                  padding: EdgeInsets.only(bottom: isElderMode ? 12 : 8),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red, size: isElderMode ? 20 : 16),
                      const SizedBox(width: 6),
                      Text(
                        '任务已逾期，请尽快完成',
                        style: TextStyle(
                          fontSize: isElderMode ? 14 : 12,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  GestureDetector(
                    onTap: onComplete,
                    child: Container(
                      width: isElderMode ? 36 : 28,
                      height: isElderMode ? 36 : 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted ? Theme.of(context).colorScheme.primary : Colors.transparent,
                        border: Border.all(
                          color: isCompleted
                              ? Theme.of(context).colorScheme.primary
                              : task.isOverdue
                                  ? Colors.red
                                  : Colors.grey[400]!,
                          width: 2,
                        ),
                      ),
                      child: isCompleted
                          ? Icon(Icons.check, color: Colors.white, size: isElderMode ? 22 : 18)
                          : task.isOverdue
                              ? Icon(Icons.warning, color: Colors.red, size: isElderMode ? 20 : 16)
                              : null,
                    ),
                  ),
                  SizedBox(width: isElderMode ? 16 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: isElderMode ? 20 : 16,
                            fontWeight: FontWeight.w500,
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            color: isCompleted ? Colors.grey : null,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          SizedBox(height: isElderMode ? 6 : 4),
                          Text(
                            task.description,
                            style: TextStyle(
                              fontSize: isElderMode ? 16 : 14,
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        SizedBox(height: isElderMode ? 6 : 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: isElderMode ? 18 : 14,
                              color: task.isOverdue ? Colors.red : Colors.grey[500],
                            ),
                            SizedBox(width: isElderMode ? 6 : 4),
                            Text(
                              _formatDeadline(task.deadline),
                              style: TextStyle(
                                fontSize: isElderMode ? 14 : 12,
                                color: task.isOverdue ? Colors.red : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: isElderMode ? 24 : 20),
                            SizedBox(width: isElderMode ? 12 : 8),
                            Text('编辑', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                          ],
                        ),
                      ),
                      if (onComplete != null)
                        PopupMenuItem(
                          value: 'complete',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: isElderMode ? 24 : 20),
                              SizedBox(width: isElderMode ? 12 : 8),
                              Text('完成', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                            ],
                          ),
                        ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red, size: isElderMode ? 24 : 20),
                            SizedBox(width: isElderMode ? 12 : 8),
                            Text('删除', style: TextStyle(color: Colors.red, fontSize: isElderMode ? 16 : 14)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') _editTask(context);
                      if (value == 'complete') onComplete?.call();
                      if (value == 'delete') onDelete();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDeadline(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);

    if (diff.isNegative) {
      return '已逾期';
    } else if (diff.inDays == 0) {
      return '今天 ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return '明天';
    } else {
      return '${deadline.month}/${deadline.day} ${deadline.hour.toString().padLeft(2, '0')}:${deadline.minute.toString().padLeft(2, '0')}';
    }
  }

  void _editTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
    );
  }

  void _showTaskDetail(BuildContext context) {
    final isElderMode = context.read<ModeProvider>().isElderMode;

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 32 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: TextStyle(
                  fontSize: isElderMode ? 26 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 20 : 16),
              if (task.description.isNotEmpty) ...[
                Text(
                  '任务描述',
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Text(
                  task.description,
                  style: TextStyle(fontSize: isElderMode ? 18 : 16),
                ),
                SizedBox(height: isElderMode ? 20 : 16),
              ],
              Row(
                children: [
                  Icon(Icons.schedule, size: isElderMode ? 24 : 16),
                  SizedBox(width: isElderMode ? 12 : 8),
                  Text(
                    '截止时间: ${_formatDeadline(task.deadline)}',
                    style: TextStyle(fontSize: isElderMode ? 18 : 14),
                  ),
                ],
              ),
              SizedBox(height: isElderMode ? 32 : 24),
              if (onComplete != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onComplete?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                    ),
                    child: Text(
                      '完成任务',
                      style: TextStyle(fontSize: isElderMode ? 20 : 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
