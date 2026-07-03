import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';

/// 任务状态管理
class TaskProvider with ChangeNotifier {
  final TaskService _service = TaskService();

  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  List<Task> get pendingTasks => _tasks.where((t) => t.status == TaskStatus.pending).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.status == TaskStatus.completed).toList();
  int get totalTasks => _tasks.length;
  int get pendingTaskCount => pendingTasks.length;
  bool get isLoading => _isLoading;

  /// 加载任务列表
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _service.getList();
    } catch (e) {
      debugPrint('加载任务列表失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 创建任务
  Future<int?> addTask(Task task) async {
    final id = await _service.create(task);
    if (id != null) {
      await loadTasks();
    }
    return id;
  }

  /// 更新任务
  Future<bool> updateTask(int id, Map<String, dynamic> data) async {
    final success = await _service.update(id, data);
    if (success) {
      await loadTasks();
    }
    return success;
  }

  /// 删除任务
  Future<bool> deleteTask(int id) async {
    final success = await _service.delete(id);
    if (success) {
      await loadTasks();
    }
    return success;
  }

  /// 完成任务
  Future<bool> completeTask(int id) async {
    final success = await _service.complete(id);
    if (success) {
      await loadTasks();
    }
    return success;
  }

  /// 获取今日用药任务数量
  int getTodayMedicationTaskCount() {
    return _tasks.where((task) {
      return task.title.contains(RegExp(r'头孢|布洛芬|奥美拉唑|阿莫西林|塞来昔布|维生素|钙片|甲钴胺'));
    }).length;
  }

  /// 获取今日用药提醒文本
  String getMedicationReminderText() {
    final count = getTodayMedicationTaskCount();
    if (count == 0) return '';
    return '今日$count次用药';
  }
}
