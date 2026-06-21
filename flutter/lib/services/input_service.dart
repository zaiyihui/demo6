import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// 多功能录入服务
class InputService {
  static final InputService _instance = InputService._internal();
  factory InputService() => _instance;
  InputService._internal();

  final ImagePicker _imagePicker = ImagePicker();

  /// 拍照
  Future<File?> takePhoto() async {
    try {
      // 检查相机权限
      final cameraStatus = await Permission.camera.request();
      if (!cameraStatus.isGranted) {
        throw Exception('相机权限未授权');
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('拍照失败: $e');
      return null;
    }
  }

  /// 从相册选择图片
  Future<List<File>> pickImages({int maxImages = 5}) async {
    try {
      // 检查存储权限
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.length > maxImages) {
        // 限制选择数量
        return images.take(maxImages).map((x) => File(x.path)).toList();
      }

      return images.map((x) => File(x.path)).toList();
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return [];
    }
  }

  /// 选择单个图片
  Future<File?> pickSingleImage() async {
    try {
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return null;
    }
  }

  /// 选择文件
  Future<List<File>> pickFiles({
    List<String>? allowedExtensions,
    int maxFiles = 5,
  }) async {
    try {
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: allowedExtensions != null ? FileType.custom : FileType.any,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.isNotEmpty) {
        if (result.files.length > maxFiles) {
          return result.files
              .take(maxFiles)
              .where((f) => f.path != null)
              .map((f) => File(f.path!))
              .toList();
        }
        return result.files
            .where((f) => f.path != null)
            .map((f) => File(f.path!))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('选择文件失败: $e');
      return [];
    }
  }

  /// 选择单个文件
  Future<File?> pickSingleFile({List<String>? allowedExtensions}) async {
    try {
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: allowedExtensions != null ? FileType.custom : FileType.any,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.isNotEmpty && result.files.first.path != null) {
        return File(result.files.first.path!);
      }
      return null;
    } catch (e) {
      debugPrint('选择文件失败: $e');
      return null;
    }
  }

  /// 录制视频
  Future<File?> recordVideo({Duration maxDuration = const Duration(minutes: 5)}) async {
    try {
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (!cameraStatus.isGranted || !micStatus.isGranted) {
        throw Exception('相机或麦克风权限未授权');
      }

      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: maxDuration,
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      debugPrint('录制视频失败: $e');
      return null;
    }
  }

  /// 从相册选择视频
  Future<File?> pickVideo() async {
    try {
      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );

      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      debugPrint('选择视频失败: $e');
      return null;
    }
  }

  /// 获取文件信息
  Map<String, dynamic> getFileInfo(File file) {
    final stat = file.statSync();
    final path = file.path;
    final extension = path.split('.').last.toLowerCase();

    return {
      'path': path,
      'name': path.split('/').last,
      'extension': extension,
      'size': stat.size,
      'sizeFormatted': _formatFileSize(stat.size),
      'modified': stat.modified,
    };
  }

  /// 格式化文件大小
  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// 检查文件类型
  String getFileType(String extension) {
    final imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    final documentExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'];
    final videoExtensions = ['mp4', 'mov', 'avi', 'mkv', 'webm'];
    final audioExtensions = ['mp3', 'wav', 'aac', 'm4a', 'ogg'];

    if (imageExtensions.contains(extension)) return 'image';
    if (documentExtensions.contains(extension)) return 'document';
    if (videoExtensions.contains(extension)) return 'video';
    if (audioExtensions.contains(extension)) return 'audio';
    return 'other';
  }
}

/// 文件上传进度回调
typedef UploadProgressCallback = void Function(int sent, int total);

/// 文件上传结果
class UploadResult {
  final bool success;
  final String? url;
  final String? error;
  final Map<String, dynamic>? data;

  UploadResult({
    required this.success,
    this.url,
    this.error,
    this.data,
  });
}
