import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/medication.dart';

/// 用药服务
class MedicationService {
  final ApiService _api = ApiService();

  /// 获取药品列表
  Future<List<Medication>> getList() async {
    try {
      final res = await _api.get(ApiConstants.medications);
      if (res.data['code'] == 0) {
        final list = res.data['data']['list'] as List;
        return list.map((e) => Medication.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 获取今日用药
  Future<TodayMedicationResult> getToday() async {
    try {
      final res = await _api.get(ApiConstants.medicationsToday);
      if (res.data['code'] == 0) {
        final data = res.data['data'];
        final list = (data['list'] as List)
            .map((e) => Medication.fromJson(e))
            .toList();
        return TodayMedicationResult(
          medications: list,
          completedCount: data['completed_count'] ?? 0,
          totalCount: data['total_count'] ?? 0,
        );
      }
      return TodayMedicationResult(medications: [], completedCount: 0, totalCount: 0);
    } catch (e) {
      return TodayMedicationResult(medications: [], completedCount: 0, totalCount: 0);
    }
  }

  /// 创建药品
  Future<int?> create(Medication medication) async {
    try {
      final res = await _api.post(
        ApiConstants.medications,
        data: medication.toJson(),
      );
      if (res.data['code'] == 0) {
        return res.data['data']['id'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新药品
  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final res = await _api.put(ApiConstants.medicationUpdate(id), data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 删除药品
  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete(ApiConstants.medicationDelete(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 标记已服用
  Future<bool> take(int id) async {
    try {
      final res = await _api.post(ApiConstants.medicationTake(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}

/// 今日用药结果
class TodayMedicationResult {
  final List<Medication> medications;
  final int completedCount;
  final int totalCount;

  TodayMedicationResult({
    required this.medications,
    required this.completedCount,
    required this.totalCount,
  });
}
