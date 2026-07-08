import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/symptom.dart';
import '../models/medical_report.dart';
import '../models/task.dart';
import '../models/medication.dart';
import '../models/user.dart';

class BackupProvider extends ChangeNotifier {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  String? _lastBackupTime;
  String? _error;

  bool get isBackingUp => _isBackingUp;
  bool get isRestoring => _isRestoring;
  String? get lastBackupTime => _lastBackupTime;
  String? get error => _error;

  Future<bool> backupData({
    required List<SymptomRecord> symptoms,
    required List<MedicalReport> reports,
    required List<Task> tasks,
    required List<Medication> medications,
    required User? user,
  }) async {
    _isBackingUp = true;
    _error = null;
    notifyListeners();

    try {
      final backupData = {
        'version': '1.0',
        'backupTime': DateTime.now().toIso8601String(),
        'user': user?.toJson() ?? {},
        'symptoms': symptoms.map((s) => s.toJson()).toList(),
        'reports': reports.map((r) => r.toJson()).toList(),
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'medications': medications.map((m) => m.toJson()).toList(),
      };

      final jsonString = json.encode(backupData);
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);

      _lastBackupTime = DateTime.now().toString();
      _isBackingUp = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isBackingUp = false;
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>> restoreData(String filePath) async {
    _isRestoring = true;
    _error = null;
    notifyListeners();

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        _error = '备份文件不存在';
        _isRestoring = false;
        notifyListeners();
        return {};
      }

      final jsonString = await file.readAsString();
      final backupData = json.decode(jsonString) as Map<String, dynamic>;

      _isRestoring = false;
      notifyListeners();
      return backupData;
    } catch (e) {
      _error = e.toString();
      _isRestoring = false;
      notifyListeners();
      return {};
    }
  }

  Future<List<Map<String, String>>> getBackupFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync().where((entity) {
        return entity is File && entity.path.contains('backup_') && entity.path.endsWith('.json');
      }).map((entity) {
        final path = (entity as File).path;
        final fileName = path.split(Platform.pathSeparator).last;
        final timestamp = fileName.replaceFirst('backup_', '').replaceFirst('.json', '');
        String dateStr;
        try {
          dateStr = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp)).toString();
        } catch (e) {
          dateStr = '未知时间';
        }
        return {'path': path, 'name': fileName, 'date': dateStr};
      }).toList();
      files.sort((a, b) => b['date']!.compareTo(a['date']!));
      return files;
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}