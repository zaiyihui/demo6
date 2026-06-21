import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/surgery.dart';

/// 手术记录服务
class SurgeryService {
  final ApiService _api = ApiService();

  /// 获取手术记录列表
  Future<List<SurgeryRecord>> getList() async {
    try {
      final res = await _api.get(ApiConstants.surgeryList);
      if (res.data['code'] == 0) {
        return List.from(res.data['data']).map((e) => SurgeryRecord.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 获取单个手术记录
  Future<SurgeryRecord?> getById(int id) async {
    try {
      final res = await _api.get('${ApiConstants.surgeryList}/$id');
      if (res.data['code'] == 0) {
        return SurgeryRecord.fromJson(res.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 创建手术记录
  Future<int?> create(SurgeryRecord record) async {
    try {
      final res = await _api.post(ApiConstants.surgeryList, data: record.toJson());
      if (res.data['code'] == 0) {
        return res.data['data']?['id'] ?? null;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 更新手术记录
  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final res = await _api.put('${ApiConstants.surgeryList}/$id', data: data);
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }

  /// 删除手术记录
  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete('${ApiConstants.surgeryList}/$id');
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}
