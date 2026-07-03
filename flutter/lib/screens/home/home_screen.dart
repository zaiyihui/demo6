import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/task.dart';
import '../../config/theme.dart';
import '../record/record_screen.dart';
import '../profile/profile_screen.dart';
import '../voice/voice_interaction_screen.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/skeleton/skeleton_loader.dart';
import '../../widgets/empty_state.dart';
import '../../utils/error_handler.dart';
import '../../services/taboo_service.dart';

Color _withAlpha(Color color, double alpha) {
  return Color.fromRGBO(
    (color.red * 255.0).round().clamp(0, 255),
    (color.green * 255.0).round().clamp(0, 255),
    (color.blue * 255.0).round().clamp(0, 255),
    alpha,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await context.read<DashboardProvider>().loadDashboard();
      await context.read<TaskProvider>().loadTasks();
      await context.read<RecoveryProvider>().loadUserProgress();
    } catch (e) {
      debugPrint('加载仪表盘数据失败: $e');
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _HomeContent(
              onRefresh: _loadData,
              isElderMode: isElderMode,
              isLoading: _isLoading,
            ),
            const RecordScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: isElderMode
        ? Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: _withAlpha(AppColors.textHint, 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: NavigationBar(
              height: 80,
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: '首页',
                ),
                NavigationDestination(
                  icon: Icon(Icons.note_alt_outlined),
                  selectedIcon: Icon(Icons.note_alt),
                  label: '记录',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outlined),
                  selectedIcon: Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
          )
        : LiquidGlass(
            borderRadius: 24,
            blur: 20,
            padding: EdgeInsets.zero,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: AppColors.glassWhiteStrong,
            isElderMode: false,
            child: NavigationBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: '首页',
                ),
                NavigationDestination(
                  icon: Icon(Icons.note_alt_outlined),
                  selectedIcon: Icon(Icons.note_alt),
                  label: '记录',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outlined),
                  selectedIcon: Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
          ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final bool isElderMode;
  final bool isLoading;

  const _HomeContent({
    required this.onRefresh,
    required this.isElderMode,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final recoveryProvider = context.watch<RecoveryProvider>();
    final userProvider = context.watch<UserProvider>();

    if (isLoading) {
      return HomeSkeleton(isElderMode: isElderMode);
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            floating: false,
            snap: false,
            title: Text(
              '你好, ${userProvider.user?.nickname ?? '用户'}',
              style: TextStyle(fontSize: isElderMode ? 20 : 18),
            ),
            actions: [
              LiquidGlassIconButton(
                icon: isElderMode ? Icons.accessibility_new : Icons.person,
                onPressed: () => _showModeSwitch(context),
                isElderMode: isElderMode,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          SliverPadding(
            padding: EdgeInsets.all(isElderMode ? 20 : 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([

                LiquidGlassCard(
                  isElderMode: isElderMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今日概览',
                        style: TextStyle(
                          fontSize: isElderMode ? 22 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isElderMode ? 16 : 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.medication,
                              label: '今日用药',
                              value: '${dashboardProvider.medicationTotalCount} 次',
                              color: AppColors.medicationPink,
                              isElderMode: isElderMode,
                            ),
                          ),
                          SizedBox(width: isElderMode ? 16 : 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.check_circle,
                              label: '待办任务',
                              value: '${taskProvider.tasks.length} 项',
                              color: AppColors.taskBlue,
                              isElderMode: isElderMode,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isElderMode ? 24 : 16),
                LiquidGlassCard(
                  isElderMode: isElderMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '康复进度',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _getPostoperativeDays(dashboardProvider),
                            style: TextStyle(fontSize: isElderMode ? 16 : 14, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      SizedBox(height: isElderMode ? 16 : 12),
                      _ProgressBar(
                        context: context,
                        progress: _calculateRecoveryProgress(dashboardProvider),
                        isElderMode: isElderMode,
                      ),
                      SizedBox(height: isElderMode ? 16 : 12),
                      _buildProgressDetails(recoveryProvider, isElderMode),
                    ],
                  ),
                ),
                SizedBox(height: isElderMode ? 24 : 16),
                Row(
                  children: [
                    Text(
                      '今日任务',
                      style: TextStyle(
                        fontSize: isElderMode ? 20 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (taskProvider.tasks.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          // 跳转到记录页面
                        },
                        child: Text(
                          '查看全部',
                          style: TextStyle(fontSize: isElderMode ? 16 : 13),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                LiquidGlassCard(
                  isElderMode: isElderMode,
                  child: taskProvider.tasks.isEmpty
                      ? TaskEmptyState(
                          isElderMode: isElderMode,
                          onAddTask: () => Navigator.pushNamed(context, '/record'),
                        )
                      : Column(
                          children: taskProvider.tasks.take(5).map((task) {
                            return _TaskItem(
                              taskId: task.id,
                              title: task.title,
                              time: task.dueTime,
                              isCompleted: task.status == TaskStatus.completed,
                              isElderMode: isElderMode,
                              taskProvider: taskProvider,
                            );
                          }).toList(),
                        ),
                ),
                SizedBox(height: isElderMode ? 24 : 16),
                Text(
                  '快捷服务',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  childAspectRatio: isElderMode ? 0.85 : 0.9,
                  crossAxisSpacing: isElderMode ? 16 : 12,
                  mainAxisSpacing: isElderMode ? 16 : 12,
                  children: [
                    _QuickServiceCard(
                      icon: Icons.mic,
                      title: '语音助手',
                      subtitle: '语音对话',
                      color: Colors.blue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VoiceInteractionScreen()),
                      ),
                      isElderMode: isElderMode,
                    ),
                    _QuickServiceCard(
                      icon: Icons.block,
                      title: '禁忌查询',
                      subtitle: '术后注意事项',
                      color: AppColors.tabooOrange,
                      onTap: () => _showTabooInfo(context),
                      isElderMode: isElderMode,
                    ),
                    _QuickServiceCard(
                      icon: Icons.file_open,
                      title: '病历管理',
                      subtitle: '上传查询',
                      color: AppColors.archiveTeal,
                      onTap: () => Navigator.pushNamed(context, '/archive'),
                      isElderMode: isElderMode,
                    ),
                    _QuickServiceCard(
                      icon: Icons.restaurant,
                      title: '饮食指南',
                      subtitle: '术后饮食建议',
                      color: Colors.green,
                      onTap: () {
                        Navigator.pushNamed(context, '/record');
                      },
                      isElderMode: isElderMode,
                    ),
                    _QuickServiceCard(
                      icon: Icons.medication,
                      title: '用药管理',
                      subtitle: '药品提醒',
                      color: AppColors.medicationPink,
                      onTap: () => Navigator.pushNamed(context, '/medications'),
                      isElderMode: isElderMode,
                    ),
                    _QuickServiceCard(
                      icon: Icons.family_restroom,
                      title: '家人共享',
                      subtitle: '进度查看',
                      color: Colors.purple,
                      onTap: () => Navigator.pushNamed(context, '/family'),
                      isElderMode: isElderMode,
                    ),
                  ],
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _StatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isElderMode,
  }) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Column(
        children: [
          Icon(icon, size: isElderMode ? 32 : 24, color: color),
          SizedBox(height: isElderMode ? 8 : 6),
          Text(value, style: TextStyle(fontSize: isElderMode ? 20 : 16, fontWeight: FontWeight.bold, color: color)),
          SizedBox(height: isElderMode ? 4 : 2),
          Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _ProgressBar({required BuildContext context, required int progress, required bool isElderMode}) {
    return Column(
      children: [
        Row(
          children: [
            Text('总体进度', style: TextStyle(fontSize: isElderMode ? 16 : 14, color: AppColors.textSecondary)),
            const Spacer(),
            Text('$progress%', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: isElderMode ? 8 : 6),
        LinearProgressIndicator(
          value: progress / 100,
          backgroundColor: AppColors.backgroundOverlay,
          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
          borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
          minHeight: isElderMode ? 12 : 8,
        ),
      ],
    );
  }

  Widget _ProgressItem({required String label, required String value, required bool isElderMode}) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: isElderMode ? 18 : 14, fontWeight: FontWeight.bold)),
        SizedBox(height: isElderMode ? 4 : 2),
        Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600])),
      ],
    );
  }

  String _getPostoperativeDays(DashboardProvider dashboardProvider) {
    if (dashboardProvider.progress != null && dashboardProvider.progress!.completedDays > 0) {
      return '术后第 ${dashboardProvider.progress!.completedDays} 天';
    }
    return '术后第 0 天';
  }

  int _calculateRecoveryProgress(DashboardProvider dashboardProvider) {
    if (dashboardProvider.progress != null) {
      return (dashboardProvider.progress!.percentage).round();
    }
    return 0;
  }

  Widget _buildProgressDetails(RecoveryProvider recoveryProvider, bool isElderMode) {
    String woundHealing = '评估中';
    String activityAbility = '评估中';
    String mentalState = '评估中';

    if (recoveryProvider.currentProgress != null) {
      final progress = recoveryProvider.currentProgress!;
      woundHealing = progress.currentPhase ?? '评估中';
      activityAbility = progress.currentPhase ?? '评估中';
      mentalState = '良好';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _ProgressItem(label: '伤口愈合', value: woundHealing, isElderMode: isElderMode),
        _ProgressItem(label: '活动能力', value: activityAbility, isElderMode: isElderMode),
        _ProgressItem(label: '精神状态', value: mentalState, isElderMode: isElderMode),
      ],
    );
  }

  Widget _TaskItem({
    required int taskId,
    required String title,
    required String time,
    required bool isCompleted,
    required bool isElderMode,
    required TaskProvider taskProvider,
  }) {
    return Semantics(
      label: '任务：$title，状态：${isCompleted ? '已完成' : '未完成'}，截止时间：$time',
      hint: '点击复选框完成任务',
      checked: isCompleted,
      onTapHint: '完成任务',
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
        child: Row(
          children: [
            Semantics(
              label: isCompleted ? '已完成复选框' : '未完成复选框',
              checked: isCompleted,
              child: Checkbox(
                value: isCompleted,
                onChanged: (val) async {
                  if (val != null && val) {
                    await taskProvider.completeTask(taskId);
                  }
                },
                activeColor: AppColors.primaryGreen,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: isElderMode ? 18 : 14,
                          decoration: isCompleted ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 2),
                  Text(time, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: AppColors.textHint)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _QuickServiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isElderMode,
  }) {
    return _QuickServiceCardWidget(
      icon: icon,
      title: title,
      subtitle: subtitle,
      color: color,
      onTap: onTap,
      isElderMode: isElderMode,
    );
  }

  void _showModeSwitch(BuildContext context) {
    final modeProvider = context.read<ModeProvider>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('切换模式'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(modeProvider.isElderMode ? Icons.check_circle : Icons.circle_outlined),
              title: const Text('长辈模式'),
              subtitle: const Text('大字体、高对比度、简化界面'),
              onTap: () async {
                  Navigator.pop(dialogContext);
                  if (!modeProvider.isElderMode) {
                    final success = await modeProvider.toggleMode();
                    if (dialogContext.mounted) {
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('已切换到长辈模式')),
                        );
                      } else {
                        showErrorToast(context, AppError.fromType(ErrorType.business, message: '切换失败，请重试'));
                      }
                    }
                  }
                },
            ),
            ListTile(
              leading: Icon(!modeProvider.isElderMode ? Icons.check_circle : Icons.circle_outlined),
              title: const Text('标准模式'),
              subtitle: const Text('完整功能、常规字体'),
              onTap: () async {
                  Navigator.pop(dialogContext);
                  if (modeProvider.isElderMode) {
                    final success = await modeProvider.toggleMode();
                    if (dialogContext.mounted) {
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('已切换到标准模式')),
                        );
                      } else {
                        showErrorToast(context, AppError.fromType(ErrorType.business, message: '切换失败，请重试'));
                      }
                    }
                  }
                },
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('取消'))],
      ),
    );
  }

  void _showTabooInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => FutureBuilder<TabooResult>(
        future: TabooService.getTaboosFromMedicalRecord(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final result = snapshot.data ?? TabooService.getDefaultTabooResult();
          
          return Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('饮食禁忌', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    if (result.isDynamic)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('根据您的医嘱', style: TextStyle(fontSize: 12, color: AppColors.primaryGreenDark)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('数据来源: ${result.source}', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 16),
                
                if (result.specificItems.isNotEmpty) ...[
                  _TabooSection(
                    title: '医嘱特别提醒',
                    items: result.specificItems,
                    color: Colors.red[700],
                  ),
                  const SizedBox(height: 16),
                ],
                
                for (final category in result.categories)
                  _TabooSection(
                    title: '${category.icon} ${category.name}',
                    items: TabooService.getItemsForCategory(category.name),
                    color: category.color,
                    description: category.description,
                  ),
                
                if (result.exerciseLimits.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _TabooSection(
                    title: '运动限制',
                    items: result.exerciseLimits,
                    color: Colors.blue[700],
                  ),
                ],
                
                if (result.advices.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('医生建议', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.green[700])),
                  const SizedBox(height: 8),
                  ...result.advices.map((advice) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.check, color: Colors.green[600], size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(advice.content)),
                      ],
                    ),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TabooSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final Color? color;
  final String? description;

  const _TabooSection({required this.title, required this.items, this.color, this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color ?? Colors.red[700])),
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(description!, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: items.map((item) => Chip(label: Text(item))).toList(),
        ),
      ],
    );
  }
}

/// 快捷服务卡片 - 带玻璃态效果和交互反馈
class _QuickServiceCardWidget extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isElderMode;

  const _QuickServiceCardWidget({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  State<_QuickServiceCardWidget> createState() => _QuickServiceCardWidgetState();
}

class _QuickServiceCardWidgetState extends State<_QuickServiceCardWidget> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isElderMode) {
      return Semantics(
        label: '快捷服务：${widget.title}，${widget.subtitle}',
        hint: '点击进入${widget.title}',
        button: true,
        onTapHint: '打开${widget.title}',
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) {
              setState(() => _isPressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => _isPressed = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              width: 140,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: _isHovered ? 0.15 : 0.1),
                    blurRadius: _isHovered ? 16 : 12,
                    offset: Offset(0, _isPressed ? 2 : (_isHovered ? 6 : 4)),
                  ),
                ],
                border: _isHovered ? Border.all(color: widget.color.withValues(alpha: 0.3), width: 2) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, size: 28, color: widget.color),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 标准模式 - 玻璃态效果
    return Semantics(
      label: '快捷服务：${widget.title}，${widget.subtitle}',
      hint: '点击进入${widget.title}',
      button: true,
      onTapHint: '打开${widget.title}',
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: _isPressed ? 0.96 : (_isHovered ? 1.03 : 1.0),
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            child: LiquidGlass(
              borderRadius: 12,
              blur: _isHovered ? 15.0 : 12.0,
              padding: const EdgeInsets.all(12),
              backgroundColor: _isHovered ? AppColors.glassWhiteStrong : AppColors.glassWhiteMedium,
              borderColor: _isHovered ? widget.color.withValues(alpha: 0.3) : AppColors.glassBorderMedium,
              elevation: _isHovered ? 8.0 : 4.0,
              enableShimmer: _isHovered,
              isElderMode: false,
              child: SizedBox(
                width: 120,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: _isHovered ? 0.15 : 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(widget.icon, size: 24, color: widget.color),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
