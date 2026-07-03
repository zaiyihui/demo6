import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/file_utils.dart' as fu;

typedef UploadProgressCallback = void Function(int sent, int total);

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

class InputService {
  static final InputService _instance = InputService._internal();
  factory InputService() => _instance;
  InputService._internal();

  final ImagePicker _imagePicker = ImagePicker();

  Future<fu.PlatformFile?> takePhoto() async {
    try {
      if (kIsWeb) {
        return _pickImageWeb(ImageSource.camera);
      }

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

      return fu.FileUtils.fromXFile(image);
    } catch (e) {
      debugPrint('拍照失败: $e');
      return null;
    }
  }

  Future<List<fu.PlatformFile>> pickImages({int maxImages = 5}) async {
    try {
      if (kIsWeb) {
        return _pickImagesWeb(maxImages);
      }

      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      final files = images.take(maxImages).map(fu.FileUtils.fromXFile).whereType<fu.PlatformFile>().toList();
      return files;
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return [];
    }
  }

  Future<fu.PlatformFile?> pickSingleImage() async {
    try {
      if (kIsWeb) {
        return _pickImageWeb(ImageSource.gallery);
      }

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

      return fu.FileUtils.fromXFile(image);
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return null;
    }
  }

  Future<List<fu.PlatformFile>> pickFiles({
    List<String>? allowedExtensions,
    int maxFiles = 5,
  }) async {
    try {
      if (kIsWeb) {
        return _pickFilesWeb(allowedExtensions, maxFiles);
      }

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
        return result.files
            .take(maxFiles)
            .where((f) => f.path != null)
            .map((f) => fu.MobileFile(f.path!))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('选择文件失败: $e');
      return [];
    }
  }

  Future<fu.PlatformFile?> pickSingleFile({List<String>? allowedExtensions}) async {
    try {
      if (kIsWeb) {
        final files = await _pickFilesWeb(allowedExtensions, 1);
        return files.isNotEmpty ? files.first : null;
      }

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
        return fu.MobileFile(result.files.first.path!);
      }
      return null;
    } catch (e) {
      debugPrint('选择文件失败: $e');
      return null;
    }
  }

  Future<fu.PlatformFile?> recordVideo({Duration maxDuration = const Duration(minutes: 5)}) async {
    try {
      if (kIsWeb) {
        return null;
      }

      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (!cameraStatus.isGranted || !micStatus.isGranted) {
        throw Exception('相机或麦克风权限未授权');
      }

      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: maxDuration,
      );

      return fu.FileUtils.fromXFile(video);
    } catch (e) {
      debugPrint('录制视频失败: $e');
      return null;
    }
  }

  Future<fu.PlatformFile?> pickVideo() async {
    try {
      if (kIsWeb) {
        return null;
      }

      final storageStatus = await Permission.storage.request();
      if (!storageStatus.isGranted) {
        throw Exception('存储权限未授权');
      }

      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );

      return fu.FileUtils.fromXFile(video);
    } catch (e) {
      debugPrint('选择视频失败: $e');
      return null;
    }
  }

  Map<String, dynamic> getFileInfo(fu.PlatformFile file) {
    final path = file.path;
    final extension = file.extension;

    return {
      'path': path,
      'name': file.name,
      'extension': extension,
      'size': file.size,
      'sizeFormatted': fu.FileUtils.formatFileSize(file.size),
    };
  }

  String getFileType(String extension) {
    return fu.FileUtils.getFileType(extension);
  }

  Future<fu.PlatformFile?> _pickImageWeb(ImageSource source) async {
    final XFile? image = await _imagePicker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    return fu.FileUtils.fromXFile(image);
  }

  Future<List<fu.PlatformFile>> _pickImagesWeb(int maxImages) async {
    final List<XFile> images = await _imagePicker.pickMultiImage(
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );
    return images.take(maxImages).map(fu.FileUtils.fromXFile).whereType<fu.PlatformFile>().toList();
  }

  Future<List<fu.PlatformFile>> _pickFilesWeb(List<String>? allowedExtensions, int maxFiles) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: maxFiles > 1,
      type: allowedExtensions != null ? FileType.custom : FileType.any,
      allowedExtensions: allowedExtensions,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.files
          .take(maxFiles)
          .map((f) => fu.WebFile(
                path: f.path ?? '',
                name: f.name,
                extension: f.extension?.toLowerCase() ?? '',
                size: f.size,
              ))
          .toList();
    }
    return [];
  }
}