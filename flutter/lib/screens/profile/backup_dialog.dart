import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../config/theme.dart';

class BackupDialog extends StatefulWidget {
  final bool isElderMode;

  const BackupDialog({super.key, required this.isElderMode});

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  bool _isRestoring = false;
  List<dynamic> _backupList = [];

  @override
  void initState() {
    super.initState();
    _loadBackupList();
  }

  Future<void> _loadBackupList() async {
    try {
      final response = await _apiService.getBackupList();
      if (!mounted) return;
      if (response.data != null && response.data['data'] != null) {
        setState(() {
          _backupList = response.data['data']['records'] ?? [];
        });
      }
    } catch (e) {
      debugPrint('加载备份列表失败: $e');
    }
  }

  Future<void> _createBackup() async {
    setState(() => _isLoading = true);
    try {
      await _apiService.createBackup();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('备份成功', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
      );
      await _loadBackupList();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('备份失败: ${e.toString()}', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _restoreBackup(int backupId) async {
    setState(() => _isRestoring = true);
    try {
      await _apiService.restoreBackup(backupId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('恢复成功', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
      );
      await _loadBackupList();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('恢复失败: ${e.toString()}', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
      );
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  Future<void> _deleteBackup(int backupId) async {
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认删除', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
        content: Text('确定要删除此备份吗？删除后无法恢复。', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('删除', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16, color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _apiService.deleteBackup(backupId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除成功', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
        );
        await _loadBackupList();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: ${e.toString()}', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16))),
        );
      }
    }
  }

  String _formatSize(int size) {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _formatTime(String time) {
    if (time.isEmpty) return '未知';
    try {
      final date = DateTime.parse(time);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return time;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('数据备份', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
      content: SizedBox(
        width: widget.isElderMode ? 400 : 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '您的康复数据已自动备份到云端',
              style: TextStyle(fontSize: widget.isElderMode ? 18 : 16),
            ),
            SizedBox(height: widget.isElderMode ? 16 : 12),
            if (_backupList.isNotEmpty)
              Text(
                '最近备份记录:',
                style: TextStyle(fontSize: widget.isElderMode ? 18 : 16, fontWeight: FontWeight.w500),
              ),
            SizedBox(height: widget.isElderMode ? 8 : 6),
            if (_backupList.isNotEmpty)
              SizedBox(
                height: widget.isElderMode ? 250 : 200,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _backupList.length,
                  itemBuilder: (context, index) {
                    final backup = _backupList[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: widget.isElderMode ? 4 : 2),
                      child: Padding(
                        padding: EdgeInsets.all(widget.isElderMode ? 12 : 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    backup['backupType'] == 'auto' ? '自动备份' : '手动备份',
                                    style: TextStyle(fontSize: widget.isElderMode ? 18 : 16, fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(height: widget.isElderMode ? 4 : 2),
                                  Text(
                                    _formatTime(backup['createdAt'] ?? ''),
                                    style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey),
                                  ),
                                  SizedBox(height: widget.isElderMode ? 4 : 2),
                                  Text(
                                    '大小: ${_formatSize(backup['size'] ?? 0)}',
                                    style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: widget.isElderMode ? 12 : 8),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.restore, size: widget.isElderMode ? 24 : 20, color: AppColors.primaryGreen),
                                  onPressed: _isRestoring ? null : () => _restoreBackup(backup['id']),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, size: widget.isElderMode ? 24 : 20, color: Colors.red),
                                  onPressed: () => _deleteBackup(backup['id']),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (_backupList.isEmpty)
              Center(
                child: Text(
                  '暂无备份记录',
                  style: TextStyle(fontSize: widget.isElderMode ? 18 : 16, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('关闭', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createBackup,
          child: _isLoading
              ? SizedBox(
                  width: widget.isElderMode ? 24 : 20,
                  height: widget.isElderMode ? 24 : 20,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('立即备份', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
        ),
      ],
    );
  }
}