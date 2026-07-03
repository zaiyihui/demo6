import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';
import 'platform_path_provider.dart';

class StorageService {
  static const String _boxName = 'medical_app';
  static const String _userKey = 'user';
  static const String _tasksKey = 'tasks';
  static const String _medicationsKey = 'medications';
  static const String _symptomsKey = 'symptoms';
  static const String _recordsKey = 'records';
  static const String _progressKey = 'progress';
  static const String _tokensKey = 'tokens';
  static const String _modeKey = 'mode';

  static Future<void> init() async {
    if (!kIsWeb) {
      final appDir = await PlatformPathProvider.getApplicationDocumentsDirectory();
      Hive.init(appDir);
    } else {
      Hive.init('');
    }
    
    Hive.registerAdapter(UserAdapter());
    
    await Hive.openBox(_boxName);
  }

  static Box _getBox() => Hive.box(_boxName);

  static Future<void> saveUser(User user) async {
    await _getBox().put(_userKey, user);
  }

  static User? getUser() {
    return _getBox().get(_userKey);
  }

  static Future<void> clearUser() async {
    await _getBox().delete(_userKey);
  }

  static Future<void> saveTasks(List<dynamic> tasks) async {
    await _getBox().put(_tasksKey, tasks);
  }

  static List<dynamic> getTasks() {
    final tasks = _getBox().get(_tasksKey);
    return tasks is List ? tasks : [];
  }

  static Future<void> saveMedications(List<dynamic> medications) async {
    await _getBox().put(_medicationsKey, medications);
  }

  static List<dynamic> getMedications() {
    final meds = _getBox().get(_medicationsKey);
    return meds is List ? meds : [];
  }

  static Future<void> saveSymptoms(List<dynamic> symptoms) async {
    await _getBox().put(_symptomsKey, symptoms);
  }

  static List<dynamic> getSymptoms() {
    final symptoms = _getBox().get(_symptomsKey);
    return symptoms is List ? symptoms : [];
  }

  static Future<void> saveRecords(List<dynamic> records) async {
    await _getBox().put(_recordsKey, records);
  }

  static List<dynamic> getRecords() {
    final records = _getBox().get(_recordsKey);
    return records is List ? records : [];
  }

  static Future<void> saveProgress(List<dynamic> progress) async {
    await _getBox().put(_progressKey, progress);
  }

  static List<dynamic> getProgress() {
    final progress = _getBox().get(_progressKey);
    return progress is List ? progress : [];
  }

  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _getBox().put(_tokensKey, {
      'access_token': accessToken,
      'refresh_token': refreshToken,
    });
  }

  static Map<String, String>? getTokens() {
    final tokens = _getBox().get(_tokensKey);
    if (tokens is Map) {
      return {
        'access_token': tokens['access_token']?.toString() ?? '',
        'refresh_token': tokens['refresh_token']?.toString() ?? '',
      };
    }
    return null;
  }

  static Future<void> clearTokens() async {
    await _getBox().delete(_tokensKey);
  }

  static Future<void> saveMode(int mode) async {
    await _getBox().put(_modeKey, mode);
  }

  static int getMode() {
    final mode = _getBox().get(_modeKey);
    return mode is int ? mode : 0;
  }

  static Future<void> clearAll() async {
    await _getBox().clear();
  }

  static Future<void> close() async {
    await Hive.close();
  }

  static bool hasData(String key) {
    return _getBox().containsKey(key);
  }
}
