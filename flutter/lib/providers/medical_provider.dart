import 'package:flutter/foundation.dart';
import '../models/medical_record.dart';
import '../models/progress.dart';
import '../services/medical_service.dart';
import '../services/progress_service.dart';
import '../utils/file_utils.dart';

/// 医嘱状态管理
class MedicalProvider with ChangeNotifier {
  final MedicalService _medicalService = MedicalService();
  final ProgressService _progressService = ProgressService();

  List<MedicalRecord> _records = [];
  RehabilitationProgress? _progress;
  MedicalRecord? _currentRecord;
  bool _isLoading = false;
  bool _isParsing = false;

  List<MedicalRecord> get records => _records;
  RehabilitationProgress? get progress => _progress;
  MedicalRecord? get currentRecord => _currentRecord;
  bool get isLoading => _isLoading;
  bool get isParsing => _isParsing;

  /// 加载医嘱列表
  Future<void> loadRecords({int page = 1}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _records = await _medicalService.getRecords(page: page);
    } catch (e) {
      // 错误处理
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 加载康复进度
  Future<void> loadProgress() async {
    try {
      _progress = await _progressService.get();
      notifyListeners();
    } catch (e) {
      // 错误处理
    }
  }

  /// 上传医嘱
  Future<int?> uploadMedical(PlatformFile file, String type) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _medicalService.upload(file, type);
      _isLoading = false;
      notifyListeners();
      return result?.recordId;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// 语音录入
  Future<String?> voiceInput(PlatformFile audioFile) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _medicalService.voice(audioFile);
      _isLoading = false;
      notifyListeners();
      return result?.text;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// 解析医嘱
  Future<bool> parseMedical(int recordId) async {
    _isParsing = true;
    notifyListeners();

    try {
      _currentRecord = await _medicalService.parse(recordId);
      _isParsing = false;
      notifyListeners();
      return _currentRecord != null;
    } catch (e) {
      _isParsing = false;
      notifyListeners();
      return false;
    }
  }

  /// 获取医嘱详情
  Future<void> loadRecordDetail(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentRecord = await _medicalService.getDetail(id);
    } catch (e) {
      // 错误处理
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 删除医嘱
  Future<bool> deleteRecord(int id) async {
    final success = await _medicalService.delete(id);
    if (success) {
      await loadRecords();
    }
    return success;
  }

  /// 更新康复进度
  Future<bool> updateProgress(RehabilitationProgress progress) async {
    final success = await _progressService.update(progress);
    if (success) {
      await loadProgress();
    }
    return success;
  }
}
