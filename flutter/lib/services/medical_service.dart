import '../config/api_constants.dart';
import '../models/medical_record.dart';
import '../utils/file_utils.dart';
import 'api_service.dart';

class UploadResult {
  final int? recordId;
  final String? fileUrl;

  UploadResult({this.recordId, this.fileUrl});
}

class VoiceResult {
  final int? recordId;
  final String? text;

  VoiceResult({this.recordId, this.text});
}

class MedicalService {
  final ApiService _api = ApiService();

  Future<UploadResult?> upload(PlatformFile file, String type) async {
    try {
      final res = await _api.uploadFile(
        ApiConstants.medicalUpload,
        filePath: file.path,
        fileKey: 'file',
        fileName: file.name,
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

  Future<VoiceResult?> voice(PlatformFile audioFile) async {
    try {
      final res = await _api.uploadFile(
        ApiConstants.medicalVoice,
        filePath: audioFile.path,
        fileKey: 'audio',
        fileName: audioFile.name,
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

  Future<MedicalRecord?> parse(int recordId) async {
    try {
      final res = await _api.post('${ApiConstants.medicalParse}/$recordId');
      if (res.data['code'] == 0) {
        return getDetail(recordId);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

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

  Future<MedicalRecord?> getDetail(int id) async {
    try {
      final res = await _api.get('${ApiConstants.medicalRecords}/$id');
      if (res.data['code'] == 0) {
        return MedicalRecord.fromJson(res.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> delete(int id) async {
    try {
      final res = await _api.delete('${ApiConstants.medicalRecords}/$id');
      return res.data['code'] == 0;
    } catch (e) {
      return false;
    }
  }
}