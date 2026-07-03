import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../models/medical_report.dart';
import '../utils/file_utils.dart' as fu;
import '../config/theme.dart';

typedef ReportUploadCallback = void Function(fu.PlatformFile file, ReportType type);

class ReportUploader extends StatefulWidget {
  final ReportUploadCallback onUpload;
  final bool isElderMode;

  const ReportUploader({
    super.key,
    required this.onUpload,
    required this.isElderMode,
  });

  @override
  State<ReportUploader> createState() => _ReportUploaderState();
}

class _ReportUploaderState extends State<ReportUploader> {
  bool _isUploading = false;
  String? _uploadStatus;
  double _uploadProgress = 0;

  // 支持的文件格式
  static const List<String> supportedFormats = ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'];
  static const int maxFileSizeMB = 20;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(widget.isElderMode ? 12 : 10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12),
                  ),
                  child: Icon(Icons.file_upload,
                      color: AppColors.primaryGreen,
                      size: widget.isElderMode ? 32 : 28),
                ),
                SizedBox(width: widget.isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '上传医疗报告',
                        style: TextStyle(
                          fontSize: widget.isElderMode ? 22 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '支持PDF、JPG、PNG、DOC等格式，单文件不超过20MB',
                        style: TextStyle(
                          fontSize: widget.isElderMode ? 16 : 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: widget.isElderMode ? 20 : 16),
            if (_isUploading)
              _buildUploadProgress()
            else
              Row(
                children: [
                  Expanded(
                    child: _UploadOptionButton(
                      icon: Icons.camera_alt,
                      label: '拍照',
                      onTap: () => _selectFromCamera(context),
                      isElderMode: widget.isElderMode,
                    ),
                  ),
                  SizedBox(width: widget.isElderMode ? 12 : 8),
                  Expanded(
                    child: _UploadOptionButton(
                      icon: Icons.photo_library,
                      label: '相册',
                      onTap: () => _selectFromGallery(context),
                      isElderMode: widget.isElderMode,
                    ),
                  ),
                  SizedBox(width: widget.isElderMode ? 12 : 8),
                  Expanded(
                    child: _UploadOptionButton(
                      icon: Icons.folder_open,
                      label: '文件',
                      onTap: () => _selectFromFiles(context),
                      isElderMode: widget.isElderMode,
                    ),
                  ),
                ],
              ),
            if (_uploadStatus != null && !_isUploading)
              Padding(
                padding: EdgeInsets.only(top: widget.isElderMode ? 12 : 8),
                child: Text(
                  _uploadStatus!,
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: _uploadStatus!.contains('失败') ? AppColors.dangerRed : AppColors.successGreen,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadProgress() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: _uploadProgress,
          backgroundColor: AppColors.progressLight,
          valueColor: AlwaysStoppedAnimation<Color>(
            _uploadProgress < 1.0 ? AppColors.accentBlue : AppColors.successGreen,
          ),
        ),
        SizedBox(height: widget.isElderMode ? 8 : 4),
        Text(
          _uploadProgress < 1.0
              ? '上传中... ${(_uploadProgress * 100).toInt()}%'
              : '上传完成',
          style: TextStyle(
            fontSize: widget.isElderMode ? 14 : 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Future<void> _selectFromCamera(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        final platformFile = fu.FileUtils.fromXFile(image);
        if (platformFile != null) {
          await _uploadFile(platformFile, ReportType.checkup);
        }
      }
    } catch (e) {
      _showError('无法访问相机，请检查权限设置');
    }
  }

  Future<void> _selectFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        final platformFile = fu.FileUtils.fromXFile(image);
        if (platformFile != null) {
          await _uploadFile(platformFile, ReportType.checkup);
        }
      }
    } catch (e) {
      _showError('无法访问相册，请检查权限设置');
    }
  }

  Future<void> _selectFromFiles(BuildContext context) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: supportedFormats,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // 验证文件大小
        final fileSizeMB = (file.size) / (1024 * 1024);
        if (fileSizeMB > maxFileSizeMB) {
          _showError('文件大小超过20MB限制');
          return;
        }

        // 根据文件扩展名确定报告类型
        final extension = file.extension?.toLowerCase() ?? '';
        ReportType reportType = ReportType.other;

        if (extension == 'pdf') {
          reportType = ReportType.checkup;
        }

        final platformFile = kIsWeb
            ? fu.WebFile(
                path: file.path ?? '',
                name: file.name,
                extension: extension,
                size: file.size,
              )
            : fu.MobileFile(file.path ?? '');

        await _uploadFile(platformFile, reportType);
      }
    } catch (e) {
      _showError('无法访问文件管理器，请检查权限设置');
    }
  }

  Future<void> _uploadFile(fu.PlatformFile file, ReportType type) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
      _uploadStatus = null;
    });

    try {
      // 模拟上传进度
      for (int i = 0; i <= 10; i++) {
        await Future.delayed(const Duration(milliseconds: 100));
        setState(() {
          _uploadProgress = i / 10;
        });
      }

      // 调用上传回调
      widget.onUpload(file, type);

      setState(() {
        _isUploading = false;
        _uploadStatus = '上传成功';
      });

      // 3秒后清除状态
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _uploadStatus = null;
          });
        }
      });
    } catch (e) {
      setState(() {
        _isUploading = false;
        _uploadStatus = '上传失败';
      });
    }
  }

  void _showError(String message) {
    setState(() {
      _uploadStatus = message;
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _uploadStatus = null;
        });
      }
    });
  }
}

class _UploadOptionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const _UploadOptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
          border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: isElderMode ? 36 : 28,
                color: Theme.of(context).colorScheme.primary),
            SizedBox(height: isElderMode ? 8 : 4),
            Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

