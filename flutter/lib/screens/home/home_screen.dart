import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/medication_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/medical_provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/task.dart';
import '../record/record_screen.dart';
import '../profile/patient_archive_screen.dart';
import '../profile/profile_screen.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/dialogs/quick_record_dialog.dart';
import '../symptom/add_symptom_screen.dart';
import '../medication/add_medication_screen.dart';
import '../diet/add_diet_screen.dart';
import '../task/add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    context.read<MedicalProvider>().loadProgress();
    context.read<MedicationProvider>().loadTodayMedications();
    context.read<TaskProvider>().loadTasks();
    context.read<SurgeryProvider>().loadRecords();
    context.read<RecoveryProvider>().loadUserProgress();
  }

  /// 显示快速记录弹窗
  void _showQuickRecord(BuildContext context, bool isElderMode) {
    QuickRecordDialog.show(
      context,
      isElderMode: isElderMode,
      onTypeSelected: (type) {
        Widget targetScreen;
        switch (type) {
          case QuickRecordType.symptom:
            targetScreen = const AddSymptomScreen();
            break;
          case QuickRecordType.medication:
            targetScreen = const AddMedicationScreen();
            break;
          case QuickRecordType.diet:
            targetScreen = const AddDietScreen();
            break;
          case QuickRecordType.task:
            targetScreen = const AddTaskScreen();
            break;
        }
        Navigator.push(context, MaterialPageRoute(builder: (_) => targetScreen));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8F5E9),
              Color(0xFFF3E5F5),
              Color(0xFFFFF8E1),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _HomeContent(
              onRefresh: _loadData,
              isElderMode: isElderMode,
            ),
            const RecordScreen(),
            const PatientArchiveScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: LiquidGlass(
        borderRadius: 24,
        blur: isElderMode ? 0 : 20,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: isElderMode ? Colors.white : const Color.fromRGBO(255, 255, 255, 0.8),
        isElderMode: isElderMode,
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
              icon: Icon(Icons.folder_special_outlined),
              selectedIcon: Icon(Icons.folder_special),
              label: '档案',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person),
              label: '我的',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showQuickRecord(context, isElderMode),
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('快速记录', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }
}

class _HomeContent extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final bool isElderMode;

  const _HomeContent({
    required this.onRefresh,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    final medicationProvider = context.watch<MedicationProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final userProvider = context.watch<UserProvider>();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            floating: true,
            snap: true,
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
                              value: '${medicationProvider.todayMedications.length} 次',
                              color: Colors.pink,
                              isElderMode: isElderMode,
                            ),
                          ),
                          SizedBox(width: isElderMode ? 16 : 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.check_circle,
                              label: '待办任务',
                              value: '${taskProvider.tasks.length} 项',
                              color: Colors.blue,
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
                            '术后第 30 天',
                            style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      SizedBox(height: isElderMode ? 16 : 12),
                      _ProgressBar(
                        context: context,
                        progress: 65,
                        isElderMode: isElderMode,
                      ),
                      SizedBox(height: isElderMode ? 16 : 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _ProgressItem(label: '伤口愈合', value: '良好', isElderMode: isElderMode),
                          _ProgressItem(label: '活动能力', value: '恢复中', isElderMode: isElderMode),
                          _ProgressItem(label: '精神状态', value: '良好', isElderMode: isElderMode),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isElderMode ? 24 : 16),
                Text(
                  '今日任务',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                LiquidGlassCard(
                  isElderMode: isElderMode,
                  child: taskProvider.tasks.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(isElderMode ? 24 : 16),
                            child: Column(
                              children: [
                                Icon(Icons.checklist, size: isElderMode ? 48 : 36, color: Colors.grey[400]),
                                SizedBox(height: isElderMode ? 12 : 8),
                                Text(
                                  '暂无待办任务',
                                  style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: taskProvider.tasks.take(3).map((task) {
                            return _TaskItem(
                              title: task.title,
                              time: task.dueTime,
                              isCompleted: task.status == TaskStatus.completed,
                              isElderMode: isElderMode,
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
                // 快捷服务入口 - 横向滚动卡片
                SizedBox(
                  height: isElderMode ? 120 : 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickServiceCard(
                        icon: Icons.block,
                        title: '禁忌查询',
                        subtitle: '术后注意事项',
                        color: Colors.orange,
                        onTap: () => _showTabooInfo(context),
                        isElderMode: isElderMode,
                      ),
                      SizedBox(width: isElderMode ? 16 : 12),
                      _QuickServiceCard(
                        icon: Icons.medical_services,
                        title: '并发症自查',
                        subtitle: '早期预警',
                        color: Colors.red,
                        onTap: () => _showComplicationCheck(context),
                        isElderMode: isElderMode,
                      ),
                      SizedBox(width: isElderMode ? 16 : 12),
                      _QuickServiceCard(
                        icon: Icons.file_open,
                        title: '病历管理',
                        subtitle: '上传查询',
                        color: Colors.teal,
                        onTap: () {
                          Navigator.pushNamed(context, '/archive');
                        },
                        isElderMode: isElderMode,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isElderMode ? 40 : 80),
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
          Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _ProgressBar({required BuildContext context, required int progress, required bool isElderMode}) {
    return Column(
      children: [
        Row(
          children: [
            Text('总体进度', style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[600])),
            const Spacer(),
            Text('$progress%', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(height: isElderMode ? 8 : 6),
        LinearProgressIndicator(
          value: progress / 100,
          backgroundColor: Colors.grey[200],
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

  Widget _TaskItem({
    required String title,
    required String time,
    required bool isCompleted,
    required bool isElderMode,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 12 : 8),
      child: Row(
        children: [
          Checkbox(value: isCompleted, onChanged: (val) {}, activeColor: const Color(0xFF4CAF50)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: isElderMode ? 18 : 14, decoration: isCompleted ? TextDecoration.lineThrough : null)),
                SizedBox(height: 2),
                Text(time, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ModuleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isElderMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(isElderMode ? 12 : 10),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(isElderMode ? 16 : 12)),
              child: Icon(icon, size: isElderMode ? 36 : 28, color: color),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(title, style: TextStyle(fontSize: isElderMode ? 18 : 14, fontWeight: FontWeight.bold)),
            SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  /// 快捷服务卡片 - 横向布局
  Widget _QuickServiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isElderMode,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isElderMode ? 140 : 120,
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isElderMode ? 10 : 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
              ),
              child: Icon(icon, size: isElderMode ? 28 : 24, color: color),
            ),
            SizedBox(height: isElderMode ? 10 : 8),
            Text(
              title,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: isElderMode ? 12 : 10,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(success ? '已切换到长辈模式' : '切换失败，请重试')),
                    );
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
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(success ? '已切换到标准模式' : '切换失败，请重试')),
                    );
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
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('饮食禁忌', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _TabooSection(title: '辛辣刺激', items: ['辣椒', '花椒', '芥末', '生姜']),
            const SizedBox(height: 16),
            _TabooSection(title: '生冷食物', items: ['冰淇淋', '冷饮', '生鱼片', '凉菜']),
            const SizedBox(height: 16),
            _TabooSection(title: '油腻食物', items: ['炸鸡', '肥肉', '薯条', '奶油']),
          ],
        ),
      ),
    );
  }

  void _showComplicationCheck(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('并发症自查功能开发中')));
  }
}

class _TabooSection extends StatelessWidget {
  final String title;
  final List<String> items;

  const _TabooSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.red[700])),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: items.map((item) => Chip(label: Text(item))).toList(),
        ),
      ],
    );
  }
}
