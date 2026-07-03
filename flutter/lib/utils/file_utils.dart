import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

abstract class PlatformFile {
  String get path;
  String get name;
  String get extension;
  int get size;
}

class MobileFile implements PlatformFile {
  @override
  final String path;
  @override
  String get name => path.split('/').last;
  @override
  String get extension => name.split('.').last.toLowerCase();
  @override
  int get size => 0;

  MobileFile(this.path);
}

class WebFile implements PlatformFile {
  @override
  final String path;
  @override
  final String name;
  @override
  final String extension;
  @override
  final int size;

  WebFile({
    required this.path,
    required this.name,
    required this.extension,
    required this.size,
  });
}

class FileUtils {
  static PlatformFile? fromXFile(XFile? xFile) {
    if (xFile == null) return null;
    if (kIsWeb) {
      final name = xFile.name;
      return WebFile(
        path: xFile.path,
        name: name,
        extension: name.split('.').last.toLowerCase(),
        size: 0,
      );
    }
    return MobileFile(xFile.path);
  }

  static String formatFileSize(int bytes) {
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

  static String getFileType(String extension) {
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