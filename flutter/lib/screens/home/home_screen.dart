import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/medication_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/medical_provider.dart';
import '../../providers/surgery_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../models/recovery.dart';
import '../medication/medication_list_screen.dart';
import '../profile/profile_screen.dart';
import '../medical/upload_screen.dart';
import '../health/health_management_screen.dart';
import '../../widgets/cards/progress_card.dart';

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

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HomeContent(
            onRefresh: _loadData,
            onGoToMedication: () => setState(() => _currentIndex = 1),
          ),
          const MedicationListScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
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
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: '用药',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
      floatingActionButton: isElderMode
          ? FloatingActionButton.large(
              onPressed: () => _showQuickActions(context),
              child: const Icon(Icons.touch_app, size: 36),
            )
          : _currentIndex == 0
              ? FloatingActionButton.extended(
                  onPressed: () => _showUploadOptions(context),
                  icon: const Icon(Icons.add),
                  label: const Text('上传医嘱'),
                )
              : null,
    );
  }

  void _showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('拍照上传'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UploadScreen(type: 'image')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UploadScreen(type: 'image')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic),
              title: const Text('语音输入'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('语音输入功能开发中')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '快捷操作',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _QuickActionButton(
                  icon: Icons.camera_alt,
                  label: '拍照',
                  onTap: () => Navigator.pop(context),
                ),
                _QuickActionButton(
                  icon: Icons.file_upload,
                  label: '上传',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UploadScreen(type: 'image')),
                    );
                  },
                ),
                _QuickActionButton(
                  icon: Icons.mic,
                  label: '语音',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final VoidCallback onGoToMedication;

  const _HomeContent({
    required this.onRefresh,
    required this.onGoToMedication,
  });

  @override
  Widget build(BuildContext context) {
    final medicalProvider = context.watch<MedicalProvider>();
    final medicationProvider = context.watch<MedicationProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final userProvider = context.watch<UserProvider>();
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '你好, ${userProvider.user?.nickname ?? '用户'}',
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
        ),
        actions: [
          IconButton(
            icon: Icon(isElderMode ? Icons.accessibility_new : Icons.person, size: isElderMode ? 28 : 24),
            onPressed: () => _showModeSwitch(context),
            tooltip: '切换模式',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          children: [
            _buildGreetingSection(context, isElderMode),
            SizedBox(height: isElderMode ? 24 : 16),
            _buildTodayTasksSection(
              context,
              medicationProvider,
              taskProvider,
              isElderMode,
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            _buildCoreModulesGrid(context, isElderMode),
            SizedBox(height: isElderMode ? 24 : 16),
            _buildRecoverySection(context, medicalProvider, isElderMode),
            SizedBox(height: isElderMode ? 24 : 16),
            _buildRecentSection(context, isElderMode),
            SizedBox(height: isElderMode ? 40 : 80),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingSection(BuildContext context, bool isElderMode) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    String greetingEmoji;

    if (hour < 6) {
      greeting = '夜深了，注意休息';
      greetingEmoji = '🌙';
    } else if (hour < 12) {
      greeting = '早上好';
      greetingEmoji = '☀️';
    } else if (hour < 14) {
      greeting = '中午好';
      greetingEmoji = '🌤️';
    } else if (hour < 18) {
      greeting = '下午好';
      greetingEmoji = '🌥️';
    } else {
      greeting = '晚上好';
      greetingEmoji = '🌙';
    }

    final dateFormat = '${now.month}月${now.day}日 ${_getWeekday(now.weekday)}';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
      ),
      padding: EdgeInsets.all(isElderMode ? 28 : 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingEmoji,
                style: TextStyle(fontSize: isElderMode ? 48 : 40),
              ),
              SizedBox(height: isElderMode ? 8 : 4),
              Text(
                greeting,
                style: TextStyle(
                  fontSize: isElderMode ? 32 : 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: isElderMode ? 4 : 2),
              Text(
                dateFormat,
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.all(isElderMode ? 16 : 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.health_and_safety,
              color: Colors.white,
              size: isElderMode ? 40 : 32,
            ),
          ),
        ],
      ),
    );
  }

  String _getWeekday(int weekday) {
    const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
    return '星期${weekdays[weekday - 1]}';
  }

  Widget _buildTodayTasksSection(
    BuildContext context,
    MedicationProvider medicationProvider,
    TaskProvider taskProvider,
    bool isElderMode,
  ) {
    final pendingMedications = medicationProvider.todayMedications;
    final pendingTasks = taskProvider.pendingTasks;
    final completedMedications = medicationProvider.completedCount;
    final totalMedications = medicationProvider.totalCount;
    final completedTasks = taskProvider.completedTasks.length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isElderMode ? 12 : 10),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                  ),
                  child: Icon(
                    Icons.checklist,
                    color: Colors.orange,
                    size: isElderMode ? 32 : 28,
                  ),
                ),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今日待办',
                        style: TextStyle(
                          fontSize: isElderMode ? 22 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isElderMode ? 4 : 2),
                      Text(
                        '用药 ${completedMedications}/${totalMedications} · 任务 ${completedTasks}/${completedTasks + pendingTasks.length}',
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 20 : 16),
            if (pendingMedications.isEmpty && pendingTasks.isEmpty)
              Container(
                padding: EdgeInsets.all(isElderMode ? 24 : 16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.celebration, color: Colors.green, size: isElderMode ? 32 : 24),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Text(
                      '太棒了！今日任务已全部完成',
                      style: TextStyle(
                        fontSize: isElderMode ? 18 : 14,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  if (pendingMedications.isNotEmpty)
                    _buildMedicationQuickActions(context, pendingMedications.first, isElderMode),
                  if (pendingMedications.isNotEmpty && pendingTasks.isNotEmpty) SizedBox(height: isElderMode ? 16 : 12),
                  if (pendingTasks.isNotEmpty) _buildTaskQuickActions(taskProvider, pendingTasks.first, isElderMode),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationQuickActions(
    BuildContext context,
    dynamic medication,
    bool isElderMode,
  ) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.medication,
            color: Theme.of(context).colorScheme.primary,
            size: isElderMode ? 32 : 24,
          ),
          SizedBox(width: isElderMode ? 12 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '待服用: ${medication.name}',
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isElderMode ? 4 : 2),
                Text(
                  medication.dosage ?? '',
                  style: TextStyle(
                    fontSize: isElderMode ? 14 : 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onGoToMedication,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(isElderMode ? 100 : 80, isElderMode ? 52 : 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 10 : 8),
              ),
            ),
            child: Text(
              '去服药',
              style: TextStyle(fontSize: isElderMode ? 16 : 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskQuickActions(
    TaskProvider taskProvider,
    dynamic task,
    bool isElderMode,
  ) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.task_alt,
            color: Colors.blue,
            size: isElderMode ? 32 : 24,
          ),
          SizedBox(width: isElderMode ? 12 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (task.dueTime.isNotEmpty)
                  Text(
                    '截止: ${task.dueTime}',
                    style: TextStyle(
                      fontSize: isElderMode ? 14 : 12,
                      color: task.isOverdue ? Colors.red : Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => taskProvider.completeTask(task.id),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(isElderMode ? 100 : 80, isElderMode ? 52 : 40),
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 10 : 8),
              ),
            ),
            child: Text(
              '完成',
              style: TextStyle(fontSize: isElderMode ? 16 : 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoreModulesGrid(BuildContext context, bool isElderMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.apps,
              color: Theme.of(context).colorScheme.primary,
              size: isElderMode ? 28 : 24,
            ),
            SizedBox(width: isElderMode ? 8 : 6),
            Text(
              '核心功能',
              style: TextStyle(
                fontSize: isElderMode ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isElderMode ? 16 : 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isElderMode ? 2 : 3,
          childAspectRatio: isElderMode ? 1.1 : 1.0,
          crossAxisSpacing: isElderMode ? 16 : 12,
          mainAxisSpacing: isElderMode ? 16 : 12,
          children: [
            _ModuleCard(
              icon: Icons.block,
              title: '禁忌查询',
              subtitle: '注意事项',
              color: Colors.orange,
              onTap: () => _showTabooInfo(context),
              isElderMode: isElderMode,
            ),
            _ModuleCard(
              icon: Icons.medical_services,
              title: '并发症自查',
              subtitle: '早期预警',
              color: Colors.red,
              onTap: () => _navigateToComplicationCheck(context),
              isElderMode: isElderMode,
            ),
            _ModuleCard(
              icon: Icons.file_open,
              title: '病历管理',
              subtitle: '上传查询',
              color: Colors.teal,
              onTap: () => _navigateToMedicalRecords(context),
              isElderMode: isElderMode,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecoverySection(
    BuildContext context,
    MedicalProvider medicalProvider,
    bool isElderMode,
  ) {
    final recoveryProvider = context.watch<RecoveryProvider>();
    final progressList = recoveryProvider.progressList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.trending_up,
              color: Theme.of(context).colorScheme.primary,
              size: isElderMode ? 28 : 24,
            ),
            SizedBox(width: isElderMode ? 8 : 6),
            Text(
              '康复计划',
              style: TextStyle(
                fontSize: isElderMode ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isElderMode ? 16 : 12),
        // 康复进度概览
        if (medicalProvider.progress != null)
          ProgressCard(
            progress: medicalProvider.progress,
            isElderMode: isElderMode,
          ),
        if (progressList.isNotEmpty) ...[
          SizedBox(height: isElderMode ? 16 : 12),
          // 康复时间线
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 16 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '康复时间线',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isElderMode ? 16 : 12),
                  _buildTimeline(progressList, isElderMode),
                ],
              ),
            ),
          ),
        ],
        if (progressList.isEmpty && medicalProvider.progress == null)
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                children: [
                  Icon(
                    Icons.trending_up,
                    size: isElderMode ? 48 : 36,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: isElderMode ? 16 : 12),
                  Text(
                    '暂无康复记录',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: isElderMode ? 8 : 4),
                  Text(
                    '添加手术记录后可记录康复进度',
                    style: TextStyle(
                      fontSize: isElderMode ? 14 : 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
        SizedBox(height: isElderMode ? 12 : 8),
        // 记录康复进度按钮
        OutlinedButton.icon(
          onPressed: () => _navigateToHealthManagement(context),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(double.infinity, isElderMode ? 52 : 44),
          ),
          icon: const Icon(Icons.add),
          label: Text(
            '记录康复进度',
            style: TextStyle(fontSize: isElderMode ? 16 : 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(List<RecoveryProgress> progresses, bool isElderMode) {
    final sorted = List.from(progresses)..sort((a, b) => b.recordDate.compareTo(a.recordDate));
    final displayList = sorted.take(3).toList(); // 只显示最近3条

    return Column(
      children: displayList.asMap().entries.map((entry) {
        final index = entry.key;
        final progress = entry.value;
        final isLast = index == displayList.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 时间线标记
            Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: progress.levelColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 32,
                    color: Colors.grey[300],
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // 内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatDate(progress.recordDate),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isElderMode ? 16 : 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: progress.levelColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          progress.levelName,
                          style: TextStyle(
                            fontSize: 12,
                            color: progress.levelColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (progress.notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        progress.notes,
                        style: TextStyle(
                          fontSize: isElderMode ? 14 : 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今天';
    } else if (diff.inDays == 1) {
      return '昨天';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}天前';
    } else {
      return '${date.month}/${date.day}';
    }
  }

  Widget _buildRecentSection(BuildContext context, bool isElderMode) {
    final surgeryProvider = context.watch<SurgeryProvider>();
    final recoveryProvider = context.watch<RecoveryProvider>();
    final recentRecords = surgeryProvider.records.take(1).toList();
    final recentProgress = recoveryProvider.progressList.take(2).toList();

    if (recentRecords.isEmpty && recentProgress.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.history,
              color: Theme.of(context).colorScheme.primary,
              size: isElderMode ? 28 : 24,
            ),
            SizedBox(width: isElderMode ? 8 : 6),
            Text(
              '最近记录',
              style: TextStyle(
                fontSize: isElderMode ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: isElderMode ? 16 : 12),
        Card(
          child: Padding(
            padding: EdgeInsets.all(isElderMode ? 16 : 12),
            child: Column(
              children: [
                if (recentRecords.isNotEmpty) _RecentSurgeryCard(record: recentRecords.first, isElderMode: isElderMode),
                if (recentRecords.isNotEmpty && recentProgress.isNotEmpty) const Divider(height: 16),
                if (recentProgress.isNotEmpty)
                  ...recentProgress.map((progress) => _RecentProgressCard(
                        progress: progress,
                        isElderMode: isElderMode,
                      )),
                SizedBox(height: isElderMode ? 12 : 8),
                OutlinedButton(
                  onPressed: () => _navigateToHealthManagement(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, isElderMode ? 52 : 44),
                  ),
                  child: Text(
                    '查看全部记录',
                    style: TextStyle(fontSize: isElderMode ? 16 : 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showTabooInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (_, controller) => _TabooInfoSheet(scrollController: controller),
      ),
    );
  }

  void _navigateToComplicationCheck(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ComplicationCheckScreen()),
    );
  }

  void _navigateToMedicalRecords(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HealthManagementScreen()),
    );
  }

  void _navigateToHealthManagement(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HealthManagementScreen()),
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
              leading: Icon(
                modeProvider.isElderMode ? Icons.check_circle : Icons.circle_outlined,
              ),
              title: const Text('长辈模式'),
              subtitle: const Text('大字体、高对比度、简化界面'),
              onTap: () async {
                Navigator.pop(dialogContext);
                if (!modeProvider.isElderMode) {
                  final success = await modeProvider.toggleMode();
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? '已切换到长辈模式' : '切换失败，请重试'),
                      ),
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: Icon(
                !modeProvider.isElderMode ? Icons.check_circle : Icons.circle_outlined,
              ),
              title: const Text('标准模式'),
              subtitle: const Text('完整功能、常规字体'),
              onTap: () async {
                Navigator.pop(dialogContext);
                if (modeProvider.isElderMode) {
                  final success = await modeProvider.toggleMode();
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? '已切换到标准模式' : '切换失败，请重试'),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isElderMode;

  const _ModuleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
        child: Container(
          padding: EdgeInsets.all(isElderMode ? 24 : 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isElderMode ? 20 : 12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: isElderMode ? 40 : 28,
                ),
              ),
              SizedBox(height: isElderMode ? 16 : 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 15,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isElderMode ? 4 : 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isElderMode ? 14 : 11,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }
}

class _RecentSurgeryCard extends StatelessWidget {
  final dynamic record;
  final bool isElderMode;

  const _RecentSurgeryCard({
    required this.record,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isElderMode ? 12 : 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(isElderMode ? 12 : 8),
          ),
          child: Icon(
            Icons.local_hospital,
            color: Theme.of(context).colorScheme.primary,
            size: isElderMode ? 28 : 22,
          ),
        ),
        SizedBox(width: isElderMode ? 12 : 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.title,
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 4 : 2),
              Text(
                record.hospital,
                style: TextStyle(
                  fontSize: isElderMode ? 14 : 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: Colors.grey),
      ],
    );
  }
}

class _RecentProgressCard extends StatelessWidget {
  final dynamic progress;
  final bool isElderMode;

  const _RecentProgressCard({
    required this.progress,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: isElderMode ? 20 : 16,
          height: isElderMode ? 20 : 16,
          decoration: BoxDecoration(
            color: progress.levelColor ?? Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: isElderMode ? 12 : 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    _formatDate(progress.recordDate),
                    style: TextStyle(
                      fontSize: isElderMode ? 16 : 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: isElderMode ? 8 : 6),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isElderMode ? 8 : 6,
                      vertical: isElderMode ? 4 : 2,
                    ),
                    decoration: BoxDecoration(
                      color: (progress.levelColor ?? Colors.grey).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(isElderMode ? 8 : 4),
                    ),
                    child: Text(
                      progress.levelName ?? '',
                      style: TextStyle(
                        fontSize: isElderMode ? 12 : 10,
                        color: progress.levelColor,
                      ),
                    ),
                  ),
                ],
              ),
              if (progress.notes?.isNotEmpty ?? false)
                Text(
                  progress.notes!,
                  style: TextStyle(
                    fontSize: isElderMode ? 14 : 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return '今天';
    if (diff.inDays == 1) return '昨天';
    return '${date.month}/${date.day}';
  }
}

class _TabooInfoSheet extends StatelessWidget {
  final ScrollController scrollController;

  const _TabooInfoSheet({required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '康复禁忌与注意事项',
              style: TextStyle(
                fontSize: isElderMode ? 24 : 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: const [
                _TabooItem(
                  icon: Icons.restaurant,
                  title: '饮食禁忌',
                  content: '术后应避免辛辣刺激食物，限制高脂肪、高盐分摄入，戒烟戒酒，多食用富含蛋白质和维生素的食物。',
                ),
                _TabooItem(
                  icon: Icons.directions_run,
                  title: '运动禁忌',
                  content: '康复期间避免剧烈运动和重体力劳动，遵医嘱进行适度活动，切勿过早进行高强度锻炼。',
                ),
                _TabooItem(
                  icon: Icons.medication,
                  title: '用药禁忌',
                  content: '按时服药，不可随意停药或更改剂量，避免与未知药物同时服用，如有不适应立即就医。',
                ),
                _TabooItem(
                  icon: Icons.smoke_free,
                  title: '生活禁忌',
                  content: '保证充足睡眠，避免熬夜，保持良好的心态，遵医嘱定期复查。',
                ),
                _TabooItem(
                  icon: Icons.water_drop,
                  title: '饮水注意',
                  content: '根据医嘱控制饮水量，心脏术后患者需注意出入量平衡。',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabooItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _TabooItem({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.orange, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ComplicationCheckScreen extends StatefulWidget {
  const ComplicationCheckScreen({super.key});

  @override
  State<ComplicationCheckScreen> createState() => _ComplicationCheckScreenState();
}

class _ComplicationCheckScreenState extends State<ComplicationCheckScreen> {
  int _currentStep = 0;
  final List<String> _selectedSymptoms = [];
  final List<Map<String, dynamic>> _symptoms = [
    {'name': '发热(体温>38°C)', 'severity': 'high'},
    {'name': '伤口红肿', 'severity': 'high'},
    {'name': '伤口渗液', 'severity': 'high'},
    {'name': '胸闷气短', 'severity': 'high'},
    {'name': '心悸心慌', 'severity': 'medium'},
    {'name': '头晕乏力', 'severity': 'medium'},
    {'name': '恶心呕吐', 'severity': 'medium'},
    {'name': '食欲不振', 'severity': 'low'},
    {'name': '睡眠不佳', 'severity': 'low'},
    {'name': '轻微疼痛', 'severity': 'low'},
  ];

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '并发症自查',
          style: TextStyle(fontSize: isElderMode ? 24 : 20),
        ),
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep++);
          } else {
            _showResult();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(isElderMode ? 140 : 120, isElderMode ? 52 : 44),
                  ),
                  child: Text(
                    _currentStep == 2 ? '查看结果' : '下一步',
                    style: TextStyle(fontSize: isElderMode ? 16 : 14),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: Text('上一步', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: Text('选择症状', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            content: _buildSymptomSelection(isElderMode),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: Text('确认选择', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            content: _buildConfirmation(isElderMode),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: Text('分析结果', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            content: _buildResult(isElderMode),
            isActive: _currentStep >= 2,
            state: StepState.indexed,
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomSelection(bool isElderMode) {
    return Wrap(
      spacing: isElderMode ? 12 : 8,
      runSpacing: isElderMode ? 12 : 8,
      children: _symptoms.map((symptom) {
        final isSelected = _selectedSymptoms.contains(symptom['name']);
        Color chipColor;
        switch (symptom['severity']) {
          case 'high':
            chipColor = Colors.red;
            break;
          case 'medium':
            chipColor = Colors.orange;
            break;
          default:
            chipColor = Colors.green;
        }

        return FilterChip(
          label: Text(
            symptom['name'],
            style: TextStyle(fontSize: isElderMode ? 18 : 14),
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedSymptoms.add(symptom['name']);
              } else {
                _selectedSymptoms.remove(symptom['name']);
              }
            });
          },
          selectedColor: chipColor.withValues(alpha: 0.2),
          checkmarkColor: chipColor,
          labelStyle: TextStyle(fontSize: isElderMode ? 18 : 14),
          padding: EdgeInsets.symmetric(
            horizontal: isElderMode ? 16 : 12,
            vertical: isElderMode ? 12 : 8,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConfirmation(bool isElderMode) {
    if (_selectedSymptoms.isEmpty) {
      return Center(
        child: Text('未选择任何症状', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '您选择了以下症状：',
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
        ),
        const SizedBox(height: 12),
        ..._selectedSymptoms.map((s) => Padding(
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: isElderMode ? 24 : 20),
                  SizedBox(width: isElderMode ? 12 : 8),
                  Text(s, style: TextStyle(fontSize: isElderMode ? 18 : 16)),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildResult(bool isElderMode) {
    if (_selectedSymptoms.isEmpty) {
      return Card(
        color: Colors.green[50],
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 32 : 24),
          child: Column(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: isElderMode ? 64 : 48),
              SizedBox(height: isElderMode ? 24 : 16),
              Text(
                '状况良好',
                style: TextStyle(
                  fontSize: isElderMode ? 28 : 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 16 : 12),
              Text(
                '未发现明显异常症状，请继续保持良好的康复习惯。',
                style: TextStyle(fontSize: isElderMode ? 18 : 14),
              ),
            ],
          ),
        ),
      );
    }

    final hasHighSeverity = _symptoms.any((s) => _selectedSymptoms.contains(s['name']) && s['severity'] == 'high');

    return Card(
      color: hasHighSeverity ? Colors.red[50] : Colors.orange[50],
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 32 : 24),
        child: Column(
          children: [
            Icon(
              hasHighSeverity ? Icons.warning : Icons.info,
              color: hasHighSeverity ? Colors.red : Colors.orange,
              size: isElderMode ? 64 : 48,
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            Text(
              hasHighSeverity ? '请及时就医' : '建议观察',
              style: TextStyle(
                fontSize: isElderMode ? 28 : 24,
                fontWeight: FontWeight.bold,
                color: hasHighSeverity ? Colors.red : Colors.orange,
              ),
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Text(
              hasHighSeverity ? '您选择的症状包含需要关注的体征，建议立即联系医生或前往医院检查。' : '您选择的症状多为常见不适，建议密切观察，如有加重请及时就医。',
              style: TextStyle(fontSize: isElderMode ? 18 : 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已记录您的症状自查结果')),
                );
              },
              icon: const Icon(Icons.save),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
              ),
              label: Text('保存结果', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            ),
          ],
        ),
      ),
    );
  }

  void _showResult() {
    setState(() => _currentStep = 2);
  }
}
