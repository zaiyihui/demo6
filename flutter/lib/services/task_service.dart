import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/task.dart';

/// 任务服务
class TaskService {
  final ApiService _api = ApiService();

  /// 获取任务列表
  Future<List<Task>> getList() async {
    try {
      final res = await _api.get(ApiConstants.tasks);
      if (res.data['code'] == 0) {
        final list = res.data['data']['list'] as List;
        return list.map((e) => Task.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 创建任务
  Future<int?> create(Task task) async {
    try {
      final res = await _api.post(
        ApiConstants.tasks,
        data: task.toJson(),
      );
      if (res.data['code'] == 0) {
        return res.data['data']['id'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新任务
  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final res = await _api.put(ApiConstants.taskUpdate(id), data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 删除任务
  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete(ApiConstants.taskDelete(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 完成任务
  Future<bool> complete(int id) async {
    try {
      final res = await _api.put(ApiConstants.taskComplete(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
