import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/task.dart';
import '../../config/theme.dart';
import '../profile/profile_screen.dart';
import '../voice/voice_interaction_screen.dart';
import '../patient_guidance/patient_guidance_screen.dart' show PatientGuidanceScreen;
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/skeleton/skeleton_loader.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/risk_warning.dart';
import '../../utils/error_handler.dart';
import '../../utils/responsive_utils.dart';

import 'widgets/home_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      body: Container(
        decoration: isElderMode ? null : const BoxDecoration(gradient: AppGradients.homeBackground),
        color: isElderMode ? AppColors.backgroundLight : null,
        child: TabBarView(
          controller: _tabController,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            _HomeContentPage(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: isElderMode
          ? Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
              child: NavigationBar(
                height: 80,
                elevation: 0,
                backgroundColor: Colors.transparent,
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) {
                  _tabController.animateTo(index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: '首页',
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
              borderRadius: 28,
              padding: EdgeInsets.zero,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              backgroundColor: AppColors.glassWhiteLight,
              borderColor: AppColors.glassBorderLight,
              elevation: 8,
              sigmaX: 20,
              sigmaY: 20,
              isElderMode: false,
              child: NavigationBar(
                elevation: 0,
                backgroundColor: Colors.transparent,
                selectedIndex: _currentIndex,
                onDestinationSelected: (index) {
                  _tabController.animateTo(index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: '首页',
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

/// 原有导航结构记录（已移除记录tab）
/// 原底部导航栏包含三个tab：首页、记录、我的
/// 原TabBarView包含三个页面：_HomeContentPage、RecordScreen、ProfileScreen
/// 移除原因：记录模块中的功能（症状、用药、报告）已分别迁移到：
/// 1. 症状 → 首页快捷服务
/// 2. 用药 → 首页快捷服务（原有入口）
/// 3. 报告 → 病案中心（首页快捷服务）

class _HomeContentPage extends StatefulWidget {
  const _HomeContentPage();

  @override
  State<_HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<_HomeContentPage> with AutomaticKeepAliveClientMixin {
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final dashboardProvider = context.read<DashboardProvider>();
      final taskProvider = context.read<TaskProvider>();
      final recoveryProvider = context.read<RecoveryProvider>();
      await dashboardProvider.loadDashboard();
      await taskProvider.loadTasks();
      await recoveryProvider.loadUserProgress();
    } catch (e) {
      debugPrint('加载仪表盘数据失败: $e');
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final dashboardProvider = context.watch<DashboardProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final recoveryProvider = context.watch<RecoveryProvider>();
    final userProvider = context.watch<UserProvider>();

    if (_isLoading) {
      return HomeSkeleton(isElderMode: isElderMode);
    }

    return RefreshIndicator(
      onRefresh: _loadData,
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
                Card(
                  elevation: isElderMode ? 8 : 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isElderMode ? 24 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(isElderMode ? 12 : 10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                              ),
                              child: Icon(Icons.health_and_safety,
                                  color: AppColors.primaryGreen, size: isElderMode ? 32 : 28),
                            ),
                            SizedBox(width: isElderMode ? 16 : 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '康复进度',
                                    style: TextStyle(
                                      fontSize: isElderMode ? 24 : 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _getPostoperativeDays(dashboardProvider),
                                    style: TextStyle(fontSize: isElderMode ? 16 : 14, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isElderMode ? 20 : 16, vertical: isElderMode ? 12 : 8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen,
                                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                              ),
                              child: Text(
                                '${_calculateRecoveryProgress(dashboardProvider)}%',
                                style: TextStyle(
                                  fontSize: isElderMode ? 24 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isElderMode ? 20 : 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
                          child: LinearProgressIndicator(
                            value: _calculateRecoveryProgress(dashboardProvider) / 100,
                            minHeight: isElderMode ? 16 : 12,
                            backgroundColor: Colors.grey[200],
                            valueColor: const AlwaysStoppedAnimation(AppColors.primaryGreen),
                          ),
                        ),
                        SizedBox(height: isElderMode ? 16 : 12),
                        _buildProgressDetails(recoveryProvider, isElderMode),
                      ],
                    ),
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
                            return HomeTaskItem(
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
                  crossAxisCount: ResponsiveUtils.getGridCrossAxisCount(context),
                  childAspectRatio: ResponsiveUtils.getGridChildAspectRatio(context),
                  crossAxisSpacing: ResponsiveUtils.getGridSpacing(context),
                  mainAxisSpacing: ResponsiveUtils.getGridSpacing(context),
                  children: [
                    _quickServiceCard(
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
                    _quickServiceCard(
                      icon: Icons.health_and_safety,
                      title: '健康指导',
                      subtitle: '症状自查·禁忌查询·饮食指南',
                      color: Colors.red,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PatientGuidanceScreen(isElderMode: isElderMode)),
                      ),
                      isElderMode: isElderMode,
                    ),
                    _quickServiceCard(
                      icon: Icons.file_open,
                      title: '病案中心',
                      subtitle: '报告管理与分析',
                      color: AppColors.archiveTeal,
                      onTap: () => Navigator.pushNamed(context, '/medical-case'),
                      isElderMode: isElderMode,
                    ),
                    _quickServiceCard(
                      icon: Icons.medication,
                      title: '用药管理',
                      subtitle: '药品提醒',
                      color: AppColors.medicationPink,
                      onTap: () => Navigator.pushNamed(context, '/medications'),
                      isElderMode: isElderMode,
                    ),
                    _quickServiceCard(
                      icon: Icons.family_restroom,
                      title: '家人共享',
                      subtitle: '进度查看',
                      color: Colors.purple,
                      onTap: () => Navigator.pushNamed(context, '/family'),
                      isElderMode: isElderMode,
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.getSpacing(context)),
                MedicalDisclaimer(isElderMode: isElderMode),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 80),
              ]),
            ),
          ),
        ],
      ),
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
        HomeProgressItem(label: '伤口愈合', value: woundHealing, isElderMode: isElderMode),
        HomeProgressItem(label: '活动能力', value: activityAbility, isElderMode: isElderMode),
        HomeProgressItem(label: '精神状态', value: mentalState, isElderMode: isElderMode),
      ],
    );
  }

  Widget _quickServiceCard({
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
  bool isHovered = false;
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isElderMode) {
      return Semantics(
        label: '快捷服务：${widget.title}，${widget.subtitle}',
        hint: '点击进入${widget.title}',
        button: true,
        onTapHint: '打开${widget.title}',
        child: MouseRegion(
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          child: GestureDetector(
            onTapDown: (_) => setState(() => isPressed = true),
            onTapUp: (_) {
              setState(() => isPressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => isPressed = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: const ElasticOutCurve(0.5),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isHovered ? 0.15 : 0.1),
                    blurRadius: isHovered ? 20 : 14,
                    offset: Offset(0, isPressed ? 2 : (isHovered ? 8 : 6)),
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(-2, -2),
                  ),
                ],
                border: isHovered ? Border.all(color: widget.color.withValues(alpha: 0.3), width: 2) : null,
              ),
              transform: Matrix4.diagonal3Values(
                isPressed ? 0.97 : (isHovered ? 1.03 : 1.0),
                isPressed ? 0.97 : (isHovered ? 1.03 : 1.0),
                1.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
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
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: '快捷服务：${widget.title}，${widget.subtitle}',
      hint: '点击进入${widget.title}',
      button: true,
      onTapHint: '打开${widget.title}',
      child: MouseRegion(
        onEnter: (_) => setState(() => isHovered = true),
        onExit: (_) => setState(() => isHovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) {
            setState(() => isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: const ElasticOutCurve(0.5),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppColors.glassWhiteLight,
              border: Border.all(color: widget.color.withValues(alpha: 0.25), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isHovered ? 0.12 : 0.06),
                  blurRadius: isHovered ? 16 : 8,
                  offset: Offset(0, isPressed ? 2 : (isHovered ? 6 : 4)),
                  spreadRadius: -2,
                ),
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(-2, -2),
                ),
              ],
              gradient: isHovered
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        Colors.white.withValues(alpha: 0.5),
                      ],
                    )
                  : null,
            ),
            transform: Matrix4.diagonal3Values(
              isPressed ? 0.98 : (isHovered ? 1.05 : 1.0),
              isPressed ? 0.98 : (isHovered ? 1.05 : 1.0),
              1.0,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: isHovered ? 20 : 12, sigmaY: isHovered ? 20 : 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(widget.icon, size: 24, color: widget.color),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryLight,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondaryLight,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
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
