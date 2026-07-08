import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/medical_provider.dart';
import '../../providers/mode_provider.dart';
import '../../utils/file_utils.dart';
import '../../widgets/risk_warning.dart';
import 'medical_list_screen.dart';
import 'medical_detail_screen.dart';

class UploadScreen extends StatefulWidget {
  final String type;

  const UploadScreen({super.key, required this.type});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final ImagePicker _picker = ImagePicker();
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    final isImage = widget.type == 'image';
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(isImage ? '拍照上传' : '文件上传', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 24 : 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: _pickFile,
                  child: Container(
                    width: double.infinity,
                    height: isElderMode ? 320 : 300,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: _selectedFile != null
                        ? isImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                                child: kIsWeb
                                    ? Image.network(
                                        _selectedFile!.path,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.network(
                                        _selectedFile!.path,
                                        fit: BoxFit.cover,
                                      ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.picture_as_pdf,
                                    size: isElderMode ? 100 : 80,
                                    color: Colors.red[400],
                                  ),
                                  SizedBox(height: isElderMode ? 20 : 16),
                                  Text(
                                    _selectedFile!.name,
                                    style: TextStyle(fontSize: isElderMode ? 18 : 16),
                                  ),
                                ],
                              )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isImage ? Icons.camera_alt : Icons.upload_file,
                                size: isElderMode ? 100 : 80,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: isElderMode ? 20 : 16),
                              Text(
                                isImage ? '点击拍摄医嘱照片' : '点击选择PDF文件',
                                style: TextStyle(
                                  fontSize: isElderMode ? 22 : 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: isElderMode ? 12 : 8),
                              Text(
                                isImage ? '支持拍照或从相册选择' : '支持PDF格式',
                                style: TextStyle(
                                  fontSize: isElderMode ? 16 : 14,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              SizedBox(height: isElderMode ? 28 : 24),
              ElevatedButton.icon(
                onPressed: _selectedFile != null && !_isUploading ? _upload : null,
                icon: _isUploading
                    ? SizedBox(
                        width: isElderMode ? 24 : 20,
                        height: isElderMode ? 24 : 20,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.cloud_upload, size: isElderMode ? 28 : 24),
                label: Text(_isUploading ? '上传中...' : '上传并解析', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                ),
              ),
              if (_selectedFile != null) ...[
                SizedBox(height: isElderMode ? 16 : 12),
                TextButton(
                  onPressed: () => setState(() => _selectedFile = null),
                  child: Text('清除选择', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                ),
              ],
              SizedBox(height: isElderMode ? 24 : 20),
              CautionTip(
                tip: '上传的医疗报告仅供参考，请以医生诊断为准。上传时请注意保护个人隐私信息，避免上传包含敏感信息的文件。',
                isElderMode: isElderMode,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      if (widget.type == 'image') {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
        );
        if (image != null) {
          setState(() => _selectedFile = FileUtils.fromXFile(image));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF选择功能开发中')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('选择失败: $e')),
        );
      }
    }
  }

  Future<void> _upload() async {
    if (_selectedFile == null) return;

    setState(() => _isUploading = true);

    final medicalProvider = context.read<MedicalProvider>();
    final recordId = await medicalProvider.uploadMedical(
      _selectedFile!,
      widget.type,
    );

    if (recordId != null && mounted) {
      final success = await medicalProvider.parseMedical(recordId);
      setState(() => _isUploading = false);

      if (success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MedicalDetailScreen(recordId: recordId),
          ),
        );
      } else if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const MedicalListScreen(),
          ),
        );
      }
    } else {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('上传失败')),
        );
      }
    }
  }
}
