import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../family/family_list_screen.dart';
import '../voice/voice_interaction_screen.dart';
import '../help/emergency_help_screen.dart';

/// 个人中心页面
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '我的',
          style: TextStyle(fontSize: isElderMode ? 24 : 18),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8F5E9),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          children: [
            LiquidGlassCard(
              isElderMode: isElderMode,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: isElderMode ? 48 : 40,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      _getNameInitial(user?.nickname ?? '用户'),
                      style: TextStyle(
                        fontSize: isElderMode ? 40 : 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: isElderMode ? 20 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.nickname ?? '用户',
                          style: TextStyle(
                            fontSize: isElderMode ? 26 : 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: isElderMode ? 8 : 4),
                        Text(
                          user?.phone ?? '',
                          style: TextStyle(
                            fontSize: isElderMode ? 18 : 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: isElderMode ? 8 : 4),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isElderMode ? 12 : 8,
                            vertical: isElderMode ? 6 : 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(isElderMode ? 8 : 4),
                          ),
                          child: Text(
                            isElderMode ? '长辈模式' : '标准模式',
                            style: TextStyle(
                              fontSize: isElderMode ? 16 : 12,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, size: isElderMode ? 28 : 24),
                    onPressed: () => _showEditProfileDialog(context, isElderMode),
                  ),
                ],
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 快捷功能入口
            LiquidGlassCard(
              isElderMode: isElderMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '快捷功能',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isElderMode ? 16 : 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickFunctionButton(
                          icon: Icons.mic,
                          label: '语音助手',
                          color: Colors.blue,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceInteractionScreen())),
                          isElderMode: isElderMode,
                        ),
                      ),
                      SizedBox(width: isElderMode ? 16 : 12),
                      Expanded(
                        child: _QuickFunctionButton(
                          icon: Icons.call,
                          label: '一键求助',
                          color: Colors.red,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyHelpScreen())),
                          isElderMode: isElderMode,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            _buildSection(
              context,
              '我的家人',
              [
                _MenuItem(
                  icon: Icons.family_restroom,
                  title: '家人管理',
                  subtitle: '绑定亲友账号，共享康复进度',
                  onTap: () => _navigateToFamilyList(context),
                ),
              ],
              isElderMode,
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            _buildSection(
              context,
              '通用设置',
              [
                _MenuItem(
                  icon: Icons.accessibility_new,
                  title: '切换模式',
                  subtitle: isElderMode ? '当前: 长辈模式' : '当前: 标准模式',
                  onTap: () => _showModeSwitchDialog(context, isElderMode),
                ),
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  title: '消息提醒',
                  subtitle: '用药提醒、任务提醒',
                  onTap: () => _showNotificationSettings(context, isElderMode),
                ),
                _MenuItem(
                  icon: Icons.backup_outlined,
                  title: '数据备份',
                  subtitle: '上次备份: 2024-01-01',
                  onTap: () => _showBackupDialog(context, isElderMode),
                ),
              ],
              isElderMode,
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            _buildSection(
              context,
              '其他',
              [
                _MenuItem(
                  icon: Icons.help_outline,
                  title: '帮助与反馈',
                  onTap: () => _showHelpDialog(context, isElderMode),
                ),
                _MenuItem(
                  icon: Icons.info_outline,
                  title: '关于我们',
                  onTap: () => _showAboutDialog(context),
                ),
              ],
              isElderMode,
            ),
            SizedBox(height: isElderMode ? 32 : 24),

            ElevatedButton(
              onPressed: () => _logout(context, isElderMode),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[50],
                foregroundColor: Colors.red,
                minimumSize: Size(double.infinity, isElderMode ? 64 : 48),
                textStyle: TextStyle(fontSize: isElderMode ? 20 : 16),
              ),
              child: const Text('退出登录'),
            ),
            SizedBox(height: isElderMode ? 40 : 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<_MenuItem> items, bool isElderMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: isElderMode ? 12 : 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: isElderMode ? 18 : 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ),
        Card(
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isElderMode ? 20 : 16,
                      vertical: isElderMode ? 8 : 0,
                    ),
                    leading: Icon(item.icon, color: Theme.of(context).primaryColor, size: isElderMode ? 28 : 24),
                    title: Text(item.title, style: TextStyle(fontSize: isElderMode ? 20 : 16)),
                    subtitle: item.subtitle != null 
                        ? Text(item.subtitle!, style: TextStyle(fontSize: isElderMode ? 16 : 12))
                        : null,
                    trailing: Icon(Icons.chevron_right, size: isElderMode ? 28 : 24),
                    onTap: item.onTap,
                  ),
                  if (index < items.length - 1) const Divider(height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getNameInitial(String name) {
    if (name.isEmpty) return '用';
    return name.substring(0, 1);
  }
}

/// 快捷功能按钮组件
class _QuickFunctionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isElderMode;

  const _QuickFunctionButton({
    required this.icon,
    required this.label,
    required this.color,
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
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
        ),
        child: Column(
          children: [
            Icon(icon, size: isElderMode ? 40 : 32, color: color),
            SizedBox(height: isElderMode ? 8 : 6),
            Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });
}

void _navigateToFamilyList(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const FamilyListScreen()),
  );
}

void _showEditProfileDialog(BuildContext context, bool isElderMode) {
  final userProvider = context.read<UserProvider>();
  final controller = TextEditingController(text: userProvider.user?.nickname);

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('编辑资料', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
      content: TextField(
        controller: controller,
        style: TextStyle(fontSize: isElderMode ? 18 : 16),
        decoration: InputDecoration(
          labelText: '昵称',
          labelStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
        ),
        ElevatedButton(
          onPressed: () async {
            final nickname = controller.text.trim();
            if (nickname.isNotEmpty) {
              await userProvider.updateProfile(nickname: nickname);
              if (context.mounted) Navigator.pop(context);
            }
            },
            child: Text('保存', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  void _showModeSwitchDialog(BuildContext context, bool isElderMode) {
    final modeProvider = context.read<ModeProvider>();
    final currentIsElderMode = modeProvider.isElderMode;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('切换模式', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: isElderMode ? 12 : 8),
            ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: isElderMode ? 8 : 0),
              leading: Icon(
                currentIsElderMode ? Icons.check_circle : Icons.circle_outlined,
                color: currentIsElderMode ? Colors.green : null,
                size: isElderMode ? 32 : 24,
              ),
              title: Text('长辈模式', style: TextStyle(fontSize: isElderMode ? 20 : 16)),
              subtitle: Text('大字体、高对比度、简化界面', style: TextStyle(fontSize: isElderMode ? 16 : 12)),
              onTap: () async {
                if (!currentIsElderMode) {
                  Navigator.pop(context);
                  await _confirmModeSwitch(context, '长辈模式', '切换到长辈模式后，字体将变大，界面更简洁，方便长辈操作。', isElderMode);
                }
              },
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: isElderMode ? 8 : 0),
              leading: Icon(
                !currentIsElderMode ? Icons.check_circle : Icons.circle_outlined,
                color: !currentIsElderMode ? Colors.green : null,
                size: isElderMode ? 32 : 24,
              ),
              title: Text('标准模式', style: TextStyle(fontSize: isElderMode ? 20 : 16)),
              subtitle: Text('完整功能、常规字体', style: TextStyle(fontSize: isElderMode ? 16 : 12)),
              onTap: () async {
                if (currentIsElderMode) {
                  Navigator.pop(context);
                  await _confirmModeSwitch(context, '标准模式', '切换到标准模式后，将恢复完整功能和常规字体大小。', isElderMode);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmModeSwitch(BuildContext context, String modeName, String description, bool isElderMode) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('确认切换到$modeName', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(description, style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            SizedBox(height: isElderMode ? 20 : 16),
            Text('确定要切换吗？', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('确定', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final modeProvider = context.read<ModeProvider>();
      await modeProvider.toggleMode();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已成功切换到$modeName', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showNotificationSettings(BuildContext context, bool isElderMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('消息提醒', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: Text('用药提醒', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('任务提醒', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              title: Text('复查提醒', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
              value: true,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('关闭', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog(BuildContext context, bool isElderMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('数据备份', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('上次备份时间: 2024-01-01 00:00', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            SizedBox(height: isElderMode ? 20 : 16),
            Text('您的康复数据已自动备份到云端', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('关闭', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('备份功能开发中', style: TextStyle(fontSize: isElderMode ? 18 : 16))),
              );
            },
            child: Text('立即备份', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context, bool isElderMode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('帮助与反馈', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Text('如有问题或建议，请联系客服', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('关闭', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: '康复陪伴助手',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 康复陪伴助手',
    );
  }

  Future<void> _logout(BuildContext context, bool isElderMode) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('退出登录', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        content: Text('确定要退出登录吗？', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('取消', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('退出', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<UserProvider>().logout();
    }
  }
