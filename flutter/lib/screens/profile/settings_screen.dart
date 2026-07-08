import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/backup_provider.dart';
import '../../providers/symptom_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/medication_provider.dart';
import '../../config/theme.dart';
import '../../models/symptom.dart';
import '../../models/task.dart';
import '../../models/medication.dart';
import '../../widgets/risk_warning.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('设置', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        backgroundColor: isElderMode ? AppColors.backgroundLight : Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        children: [
          _SectionTitle(title: '账号设置', isElderMode: isElderMode),
          _SettingsCard(
            icon: Icons.person,
            title: '个人信息',
            subtitle: userProvider.user?.nickname ?? '点击修改',
            onTap: () => _showProfileEdit(context, isElderMode),
            isElderMode: isElderMode,
          ),
          _SettingsCard(
            icon: Icons.lock,
            title: '修改密码',
            subtitle: '保护账号安全',
            onTap: () => _showChangePassword(context, isElderMode),
            isElderMode: isElderMode,
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: '系统设置', isElderMode: isElderMode),
          _SettingsCard(
            icon: Icons.accessibility_new,
            title: '长辈模式',
            subtitle: isElderMode ? '已开启' : '未开启',
            onTap: () => _toggleMode(context),
            isElderMode: isElderMode,
            trailing: Switch(
              value: isElderMode,
              onChanged: (value) => _toggleMode(context),
            ),
          ),
          _SettingsCard(
            icon: Icons.notifications,
            title: '通知提醒',
            subtitle: '用药提醒、任务通知',
            onTap: () => _showNotificationSettings(context, isElderMode),
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          _SettingsCard(
            icon: Icons.language,
            title: '语言设置',
            subtitle: '简体中文',
            onTap: () {},
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: '数据管理', isElderMode: isElderMode),
          _SettingsCard(
            icon: Icons.backup,
            title: '数据备份',
            subtitle: '备份您的健康数据',
            onTap: () => _showBackupOption(context, isElderMode),
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          _SettingsCard(
            icon: Icons.delete,
            title: '清除缓存',
            subtitle: '清除本地缓存数据',
            onTap: () => _clearCache(context, isElderMode),
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: '关于', isElderMode: isElderMode),
          _SettingsCard(
            icon: Icons.info,
            title: '关于我们',
            subtitle: '康复陪伴助手 v1.0.0',
            onTap: () {},
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          _SettingsCard(
            icon: Icons.help,
            title: '帮助与反馈',
            subtitle: '获取使用帮助',
            onTap: () {},
            isElderMode: isElderMode,
            trailing: const Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => _logout(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[500],
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              ),
            ),
            child: Text('退出登录', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  void _showProfileEdit(BuildContext context, bool isElderMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: isElderMode ? 24 : 20,
          right: isElderMode ? 24 : 20,
          top: isElderMode ? 24 : 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + (isElderMode ? 24 : 20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('修改昵称', style: TextStyle(fontSize: isElderMode ? 22 : 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: '新昵称',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('取消', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('保存', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePassword(BuildContext context, bool isElderMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: isElderMode ? 24 : 20,
          right: isElderMode ? 24 : 20,
          top: isElderMode ? 24 : 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + (isElderMode ? 24 : 20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('修改密码', style: TextStyle(fontSize: isElderMode ? 22 : 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: '当前密码',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: '新密码',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: '确认新密码',
                labelStyle: TextStyle(fontSize: isElderMode ? 16 : 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('取消', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('保存', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _toggleMode(BuildContext context) {
    final modeProvider = context.read<ModeProvider>();
    modeProvider.toggleMode();
  }

  void _showNotificationSettings(BuildContext context, bool isElderMode) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(isElderMode ? 24 : 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('通知设置', style: TextStyle(fontSize: isElderMode ? 22 : 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _NotificationItem(title: '用药提醒', isElderMode: isElderMode),
            _NotificationItem(title: '任务通知', isElderMode: isElderMode),
            _NotificationItem(title: '健康报告', isElderMode: isElderMode),
            _NotificationItem(title: '系统消息', isElderMode: isElderMode),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('完成', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
            ),
          ],
        ),
      ),
    );
  }

  void _showBackupOption(BuildContext context, bool isElderMode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _BackupBottomSheet(isElderMode: isElderMode),
    );
  }

  void _clearCache(BuildContext context, bool isElderMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('清除缓存', style: TextStyle(fontSize: isElderMode ? 20 : 18)),
        content: Text('确定要清除所有缓存数据吗？此操作不可恢复。', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('缓存已清除')),
              );
            },
            child: Text('确定', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    userProvider.logout();
    Navigator.pushReplacementNamed(context, '/login');
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isElderMode;

  const _SectionTitle({required this.title, required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isElderMode ? 18 : 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isElderMode;
  final Widget? trailing;

  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.isElderMode,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: ListTile(
        leading: Icon(icon, size: isElderMode ? 32 : 24),
        title: Text(title, style: TextStyle(fontSize: isElderMode ? 18 : 16)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[500])),
        onTap: onTap,
        trailing: trailing ?? const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final String title;
  final bool isElderMode;

  const _NotificationItem({required this.title, required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: TextStyle(fontSize: isElderMode ? 18 : 16)),
      trailing: Switch(value: true, onChanged: (value) {}),
    );
  }
}

class _BackupBottomSheet extends StatefulWidget {
  final bool isElderMode;

  const _BackupBottomSheet({required this.isElderMode});

  @override
  State<_BackupBottomSheet> createState() => _BackupBottomSheetState();
}

class _BackupBottomSheetState extends State<_BackupBottomSheet> {
  List<Map<String, String>> _backupFiles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBackupFiles();
  }

  Future<void> _loadBackupFiles() async {
    final backupProvider = Provider.of<BackupProvider>(context, listen: false);
    _backupFiles = await backupProvider.getBackupFiles();
    setState(() => _isLoading = false);
  }

  Future<void> _performBackup() async {
    final backupProvider = Provider.of<BackupProvider>(context, listen: false);
    final symptomProvider = Provider.of<SymptomProvider>(context, listen: false);
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final medicationProvider = Provider.of<MedicationProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final success = await backupProvider.backupData(
      symptoms: symptomProvider.symptoms,
      reports: reportProvider.reports,
      tasks: taskProvider.tasks,
      medications: medicationProvider.medications,
      user: userProvider.user,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isElderMode ? '备份成功' : '备份成功')),
        );
        await _loadBackupFiles();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isElderMode ? '备份失败，请重试' : '备份失败')),
        );
      }
    }
  }

  Future<void> _restoreBackup(String filePath) async {
    final backupProvider = Provider.of<BackupProvider>(context, listen: false);
    final symptomProvider = Provider.of<SymptomProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final medicationProvider = Provider.of<MedicationProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认恢复', style: TextStyle(fontSize: widget.isElderMode ? 20 : 18)),
        content: Text('恢复将覆盖当前数据，确定要继续吗？', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final backupData = await backupProvider.restoreData(filePath);
              if (backupData.isNotEmpty) {
                if (backupData['symptoms'] != null) {
                  for (var json in (backupData['symptoms'] as List)) {
                    final symptom = SymptomRecord.fromJson(json);
                    try {
                      await symptomProvider.addSymptom(symptom);
                    } catch (_) {}
                  }
                }
                if (backupData['tasks'] != null) {
                  for (var json in (backupData['tasks'] as List)) {
                    final task = Task.fromJson(json);
                    try {
                      await taskProvider.addTask(task);
                    } catch (_) {}
                  }
                }
                if (backupData['medications'] != null) {
                  for (var json in (backupData['medications'] as List)) {
                    final medication = Medication.fromJson(json);
                    try {
                      await medicationProvider.addMedication(medication);
                    } catch (_) {}
                  }
                }
                await _loadBackupFiles();
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text(widget.isElderMode ? '恢复成功' : '恢复成功')),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text(widget.isElderMode ? '恢复失败' : '恢复失败')),
                  );
                }
              }
            },
            child: Text('确定', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
        ],
      ),
    );
  }

  void _deleteBackup(String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('删除备份', style: TextStyle(fontSize: widget.isElderMode ? 20 : 18)),
        content: Text('确定要删除此备份文件吗？', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              if (!mounted) return;
              final backupProvider = Provider.of<BackupProvider>(context, listen: false);
              await backupProvider.deleteBackupFile(filePath);
              await _loadBackupFiles();
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('已删除')),
                );
              }
            },
            child: Text('确定', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backupProvider = Provider.of<BackupProvider>(context);

    return Container(
      padding: EdgeInsets.only(
        left: widget.isElderMode ? 24 : 20,
        right: widget.isElderMode ? 24 : 20,
        top: widget.isElderMode ? 24 : 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + (widget.isElderMode ? 24 : 20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('数据备份', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: backupProvider.isBackingUp ? null : _performBackup,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, widget.isElderMode ? 56 : 48),
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              textStyle: TextStyle(fontSize: widget.isElderMode ? 18 : 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12),
              ),
            ),
            child:
                backupProvider.isBackingUp ? const CircularProgressIndicator(color: Colors.white) : const Text('立即备份'),
          ),
          const SizedBox(height: 16),
          RiskWarningCard(
            title: '数据备份提醒',
            description: '数据备份仅保存本地数据，恢复操作将覆盖当前所有数据。建议定期进行备份，并在恢复前确认当前数据已保存。备份文件存储在本地设备，请注意保护设备安全。',
            recommendation: '建议每周至少备份一次，重要操作前手动备份。',
            isElderMode: widget.isElderMode,
          ),
          const SizedBox(height: 24),
          Text('备份历史', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_backupFiles.isEmpty)
            Text('暂无备份记录', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, color: Colors.grey[500]))
          else
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: _backupFiles.length,
                itemBuilder: (context, index) {
                  final file = _backupFiles[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: widget.isElderMode ? 12 : 8),
                    child: ListTile(
                      title: Text(file['name']!, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
                      subtitle: Text(file['date']!,
                          style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.restore, size: widget.isElderMode ? 24 : 20),
                            onPressed: () => _restoreBackup(file['path']!),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, size: widget.isElderMode ? 24 : 20, color: Colors.red[500]),
                            onPressed: () => _deleteBackup(file['path']!, file['name']!),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
