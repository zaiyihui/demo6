import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/mode_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../models/symptom.dart';
import '../../models/diet_log.dart';

/// 记录页面 - 症状追踪、用药日志、饮食日志
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('记录'),
        centerTitle: true,
      ),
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
          ),
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: const [
            _SymptomTrackingTab(),
            _MedicationLogTab(),
            _DietLogTab(),
          ],
        ),
      ),
      bottomNavigationBar: LiquidGlass(
        borderRadius: 24,
        blur: isElderMode ? 0 : 20,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(16),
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
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon: Icon(Icons.medical_services),
              label: '症状',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              selectedIcon: Icon(Icons.medication),
              label: '用药',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_outlined),
              selectedIcon: Icon(Icons.restaurant),
              label: '饮食',
            ),
          ],
        ),
      ),
    );
  }
}

/// 症状追踪标签页
class _SymptomTrackingTab extends StatelessWidget {
  const _SymptomTrackingTab();

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isElderMode ? 12 : 10),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                      ),
                      child: Icon(Icons.add_chart, color: Colors.red, size: isElderMode ? 32 : 28),
                    ),
                    SizedBox(width: isElderMode ? 16 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '记录症状',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '方便与医师沟通病情',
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
                ElevatedButton.icon(
                  onPressed: () => _showSymptomEntryDialog(context),
                  icon: Icon(isElderMode ? Icons.add_circle : Icons.add),
                  label: Text(isElderMode ? '添加症状记录' : '添加'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 20 : 16),
          Text(
            '常见症状',
            style: TextStyle(
              fontSize: isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          Wrap(
            spacing: isElderMode ? 12 : 8,
            runSpacing: isElderMode ? 12 : 8,
            children: CommonSymptoms.symptoms.take(12).map((symptom) {
              return LiquidGlassButton(
                isElderMode: isElderMode,
                onPressed: () => _showSymptomEntryDialog(context, presetSymptom: symptom),
                child: Text(
                  symptom,
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 14,
                    color: Colors.black87,
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          Text(
            '近期记录',
            style: TextStyle(
              fontSize: isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(isElderMode ? 32 : 24),
                child: Column(
                  children: [
                    Icon(Icons.note_outlined, size: isElderMode ? 64 : 48, color: Colors.grey[400]),
                    SizedBox(height: isElderMode ? 16 : 12),
                    Text(
                      '暂无症状记录',
                      style: TextStyle(
                        fontSize: isElderMode ? 18 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSymptomEntryDialog(BuildContext context, {String? presetSymptom}) {
    final modeProvider = context.read<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    String selectedSeverity = 'mild';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(isElderMode ? 32 : 24)),
          ),
          padding: EdgeInsets.all(isElderMode ? 32 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 20),
              Text(
                '记录症状',
                style: TextStyle(
                  fontSize: isElderMode ? 26 : 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),
              Text(
                '症状名称',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              Text(
                presetSymptom ?? '请选择或输入症状',
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  color: presetSymptom != null ? Colors.black87 : Colors.grey,
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),
              Text(
                '严重程度',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              Row(
                children: [
                  _buildSeverityOption(context, '轻微', 'mild', Colors.green, selectedSeverity, (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '中等', 'moderate', Colors.orange, selectedSeverity, (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '严重', 'severe', Colors.red, selectedSeverity, (val) => setState(() => selectedSeverity = val!)),
                ],
              ),
              SizedBox(height: isElderMode ? 24 : 16),
              Text(
                '详细描述（可选）',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              TextField(
                maxLines: 3,
                style: TextStyle(fontSize: isElderMode ? 18 : 16),
                decoration: InputDecoration(
                  hintText: '请描述症状的具体表现...',
                  hintStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
                ),
              ),
              SizedBox(height: isElderMode ? 32 : 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('症状记录已保存')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                ),
                child: Text(
                  '保存记录',
                  style: TextStyle(fontSize: isElderMode ? 20 : 18),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeverityOption(BuildContext context, String label, String value, Color color, String selected, Function(String?) onChanged) {
    final modeProvider = context.read<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final isSelected = selected == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.2) : Colors.grey[100],
            borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: color,
                size: isElderMode ? 32 : 24,
              ),
              SizedBox(height: isElderMode ? 8 : 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  color: isSelected ? color : Colors.grey[600],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 用药日志标签页
class _MedicationLogTab extends StatelessWidget {
  const _MedicationLogTab();

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isElderMode ? 12 : 10),
                      decoration: BoxDecoration(
                        color: Colors.pink[100],
                        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                      ),
                      child: Icon(Icons.medication, color: Colors.pink, size: isElderMode ? 32 : 28),
                    ),
                    SizedBox(width: isElderMode ? 16 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '用药日志',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '记录服药信息，便于跟踪',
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
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/medication/add');
                  },
                  icon: Icon(isElderMode ? Icons.add_circle : Icons.add),
                  label: Text(isElderMode ? '添加用药记录' : '添加'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          Text(
            '今日用药',
            style: TextStyle(
              fontSize: isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(isElderMode ? 32 : 24),
                child: Column(
                  children: [
                    Icon(Icons.medication_outlined, size: isElderMode ? 64 : 48, color: Colors.grey[400]),
                    SizedBox(height: isElderMode ? 16 : 12),
                    Text(
                      '暂无用药记录',
                      style: TextStyle(
                        fontSize: isElderMode ? 18 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: isElderMode ? 16 : 8),
                    Text(
                      '点击上方按钮添加用药记录',
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 饮食日志标签页
class _DietLogTab extends StatelessWidget {
  const _DietLogTab();

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 三餐拍照功能
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isElderMode ? 12 : 10),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                      ),
                      child: Icon(Icons.camera_alt, color: Colors.orange, size: isElderMode ? 32 : 28),
                    ),
                    SizedBox(width: isElderMode ? 16 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '饮食记录',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '拍照留存，分析食物',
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
                Row(
                  children: [
                    Expanded(
                      child: _MealTypeButton(
                        icon: '🌅',
                        label: '早餐',
                        onTap: () => _showMealLogDialog(context, 'breakfast'),
                        isElderMode: isElderMode,
                      ),
                    ),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Expanded(
                      child: _MealTypeButton(
                        icon: '☀️',
                        label: '午餐',
                        onTap: () => _showMealLogDialog(context, 'lunch'),
                        isElderMode: isElderMode,
                      ),
                    ),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Expanded(
                      child: _MealTypeButton(
                        icon: '🌙',
                        label: '晚餐',
                        onTap: () => _showMealLogDialog(context, 'dinner'),
                        isElderMode: isElderMode,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          // 风险预警
          LiquidGlassCard(
            isElderMode: isElderMode,
            borderColor: Colors.orange.withValues(alpha: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange, size: isElderMode ? 28 : 24),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Text(
                      '忌口隐患食材',
                      style: TextStyle(
                        fontSize: isElderMode ? 20 : 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[800],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Text(
                  '以下食物可能影响伤口愈合或引起不适：',
                  style: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Wrap(
                  spacing: isElderMode ? 8 : 6,
                  runSpacing: isElderMode ? 8 : 6,
                  children: RiskFoodDatabase.riskFoods.keys.take(8).map((food) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isElderMode ? 16 : 12,
                        vertical: isElderMode ? 8 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Text(
                        food,
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 12,
                          color: Colors.orange[800],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          // 推荐食物
          LiquidGlassCard(
            isElderMode: isElderMode,
            borderColor: Colors.green.withValues(alpha: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: isElderMode ? 28 : 24),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Text(
                      '推荐食物',
                      style: TextStyle(
                        fontSize: isElderMode ? 20 : 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Text(
                  '以下食物有助于术后恢复：',
                  style: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Wrap(
                  spacing: isElderMode ? 8 : 6,
                  runSpacing: isElderMode ? 8 : 6,
                  children: RiskFoodDatabase.recommendedFoods.keys.take(8).map((food) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isElderMode ? 16 : 12,
                        vertical: isElderMode ? 8 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                        border: Border.all(color: Colors.green[200]!),
                      ),
                      child: Text(
                        food,
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 12,
                          color: Colors.green[800],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMealLogDialog(BuildContext context, String mealType) {
    final modeProvider = context.read<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final ImagePicker picker = ImagePicker();

    String mealTypeText;
    switch (mealType) {
      case 'breakfast':
        mealTypeText = '早餐';
        break;
      case 'lunch':
        mealTypeText = '午餐';
        break;
      default:
        mealTypeText = '晚餐';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(isElderMode ? 32 : 24)),
        ),
        padding: EdgeInsets.all(isElderMode ? 32 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 20),
            Text(
              '记录$mealTypeText',
              style: TextStyle(
                fontSize: isElderMode ? 26 : 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isElderMode ? 32 : 24),
            Row(
              children: [
                Expanded(
                  child: _PhotoOptionButton(
                    icon: Icons.camera_alt,
                    label: '拍照',
                    onTap: () async {
                      Navigator.pop(context);
                      final XFile? image = await picker.pickImage(source: ImageSource.camera);
                      if (image != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('照片已保存，正在分析...')),
                        );
                      }
                    },
                    isElderMode: isElderMode,
                  ),
                ),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: _PhotoOptionButton(
                    icon: Icons.photo_library,
                    label: '相册',
                    onTap: () async {
                      Navigator.pop(context);
                      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('照片已选择，正在分析...')),
                        );
                      }
                    },
                    isElderMode: isElderMode,
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                '取消',
                style: TextStyle(fontSize: isElderMode ? 18 : 16),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }
}

class _MealTypeButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const _MealTypeButton({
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
        padding: EdgeInsets.symmetric(vertical: isElderMode ? 20 : 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
        ),
        child: Column(
          children: [
            Text(icon, style: TextStyle(fontSize: isElderMode ? 36 : 28)),
            SizedBox(height: isElderMode ? 8 : 4),
            Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoOptionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const _PhotoOptionButton({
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
        padding: EdgeInsets.all(isElderMode ? 24 : 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
          border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: isElderMode ? 48 : 36, color: Theme.of(context).colorScheme.primary),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
