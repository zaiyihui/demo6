import 'dart:io';
import 'api_service.dart';
import '../config/api_constants.dart';
import '../models/medical_record.dart';

/// 医嘱服务
class MedicalService {
  final ApiService _api = ApiService();

  /// 上传医嘱(图片/PDF)
  Future<UploadResult?> upload(File file, String type) async {
    try {
      final res = await _api.uploadFile(
        ApiConstants.medicalUpload,
        filePath: file.path,
        fileKey: 'file',
        data: {'type': type},
      );
      if (res.data['code'] == 0) {
        return UploadResult(
          recordId: res.data['data']['record_id'],
          fileUrl: res.data['data']['file_url'],
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 语音录入
  Future<VoiceResult?> voice(File audioFile) async {
    try {
      final res = await _api.uploadFile(
        ApiConstants.medicalVoice,
        filePath: audioFile.path,
        fileKey: 'audio',
      );
      if (res.data['code'] == 0) {
        return VoiceResult(
          recordId: res.data['data']['record_id'],
          text: res.data['data']['text'],
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 解析医嘱
  Future<MedicalRecord?> parse(int recordId) async {
    try {
      final res = await _api.post('${ApiConstants.medicalParse}/$recordId');
      if (res.data['code'] == 0) {
        // 重新获取详情
        return getDetail(recordId);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 获取医嘱列表
  Future<List<MedicalRecord>> getRecords({int page = 1, int pageSize = 20}) async {
    try {
      final res = await _api.get(
        ApiConstants.medicalRecords,
        queryParameters: {'page': page, 'page_size': pageSize},
      );
      if (res.data['code'] == 0) {
        final list = res.data['data']['list'] as List;
        return list.map((e) => MedicalRecord.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 获取医嘱详情
  Future<MedicalRecord?> getDetail(int id) async {
    try {
      final res = await _api.get(ApiConstants.medicalRecordDetail(id));
      if (res.data['code'] == 0) {
        return MedicalRecord.fromJson(res.data['data']['record']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 删除医嘱
  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete(ApiConstants.medicalRecordDetail(id));
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}

/// 上传结果
class UploadResult {
  final int recordId;
  final String fileUrl;

  UploadResult({required this.recordId, required this.fileUrl});
}

/// 语音录入结果
class VoiceResult {
  final int recordId;
  final String text;

  VoiceResult({required this.recordId, required this.text});
}
