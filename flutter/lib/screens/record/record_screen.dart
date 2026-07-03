import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/report_uploader.dart';
import '../../widgets/empty_state.dart';
import '../../models/symptom.dart';
import '../../models/medical_report.dart';
import '../../config/theme.dart';
import '../../utils/file_utils.dart';
import 'report_detail_screen.dart';
import '../symptom/complication_check_screen.dart';

Color _withAlpha(Color color, double alpha) {
  return Color.fromRGBO(
    (color.r * 255.0).round().clamp(0, 255),
    (color.g * 255.0).round().clamp(0, 255),
    (color.b * 255.0).round().clamp(0, 255),
    alpha,
  );
}

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    Future.microtask(() {
      context.read<ReportProvider>().loadReports();
    });
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      switch (_tabController.index) {
        case 0:
          break;
        case 1:
          break;
        case 2:
          context.read<ReportProvider>().loadReports();
          break;
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '健康记录',
          style: TextStyle(fontSize: isElderMode ? 24 : 20),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: isElderMode,
          tabAlignment: isElderMode ? TabAlignment.center : TabAlignment.fill,
          labelPadding: EdgeInsets.symmetric(horizontal: isElderMode ? 24 : 8),
          labelStyle: TextStyle(
            fontSize: isElderMode ? 18 : 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: isElderMode ? 17 : 13,
          ),
          tabs: [
            Tab(
              icon: Icon(isElderMode ? Icons.medical_services : Icons.medical_services_outlined,
                  size: isElderMode ? 28 : 22),
              text: '症状',
              height: isElderMode ? 72 : 56,
            ),
            Tab(
              icon: Icon(isElderMode ? Icons.medication : Icons.medication_outlined, size: isElderMode ? 28 : 22),
              text: '用药',
              height: isElderMode ? 72 : 56,
            ),
            Tab(
              icon: Icon(isElderMode ? Icons.description : Icons.description_outlined, size: isElderMode ? 28 : 22),
              text: '报告',
              height: isElderMode ? 72 : 56,
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: TabBarView(
          controller: _tabController,
          children: const [
            _SymptomTrackingTab(),
            _MedicationPhaseTab(),
            _MedicalReportTab(),
          ],
        ),
      ),
    );
  }
}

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
          // 并发症自查区域 - 突出显示
          Container(
            margin: EdgeInsets.only(bottom: isElderMode ? 24 : 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF0F0), Color(0xFFFFE0E0)],
              ),
              borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
              border: Border.all(color: _withAlpha(AppColors.dangerRed, 0.4)),
              boxShadow: [
                BoxShadow(
                  color: _withAlpha(AppColors.dangerRed, 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(isElderMode ? 20 : 16),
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
                      child: Icon(Icons.health_and_safety_outlined, color: Colors.red, size: isElderMode ? 32 : 28),
                    ),
                    SizedBox(width: isElderMode ? 16 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '并发症自查',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'AI辅助分析，及时发现风险',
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
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ComplicationCheckScreen(isElderMode: isElderMode),
                            ),
                          );
                        },
                        icon: Icon(Icons.arrow_forward, size: isElderMode ? 28 : 22),
                        label: Text(isElderMode ? '开始自查' : '开始分析'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                          backgroundColor: Colors.red[600],
                          foregroundColor: Colors.white,
                          textStyle: TextStyle(fontSize: isElderMode ? 20 : 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isElderMode ? 16 : 12),
                Text(
                  '常见术后症状',
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                Wrap(
                  spacing: isElderMode ? 10 : 8,
                  runSpacing: isElderMode ? 10 : 8,
                  children: [
                    _buildSymptomTag('发热', Colors.orange, isElderMode),
                    _buildSymptomTag('疼痛', Colors.blue, isElderMode),
                    _buildSymptomTag('恶心呕吐', Colors.purple, isElderMode),
                    _buildSymptomTag('伤口红肿', Colors.green, isElderMode),
                    _buildSymptomTag('呼吸困难', Colors.red, isElderMode),
                    _buildSymptomTag('头晕乏力', Colors.grey, isElderMode),
                  ],
                ),
              ],
            ),
          ),

          // 症状记录区域
          Text(
            '症状记录',
            style: TextStyle(
              fontSize: isElderMode ? 22 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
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
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                      ),
                      child: Icon(Icons.add_chart, color: Colors.blue, size: isElderMode ? 32 : 28),
                    ),
                    SizedBox(width: isElderMode ? 16 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '记录症状',
                            style: TextStyle(
                              fontSize: isElderMode ? 20 : 16,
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
                  icon: Icon(isElderMode ? Icons.add_circle : Icons.add, size: isElderMode ? 28 : 22),
                  label: Text(isElderMode ? '添加症状记录' : '添加症状'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                    textStyle: TextStyle(fontSize: isElderMode ? 20 : 16),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 20 : 16),
          Text(
            '常见症状',
            style: TextStyle(
              fontSize: isElderMode ? 18 : 15,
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
              fontSize: isElderMode ? 18 : 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          LiquidGlassCard(
            isElderMode: isElderMode,
            child: SymptomEmptyState(
              isElderMode: isElderMode,
              onAddSymptom: () => _showSymptomEntryDialog(context),
            ),
          ),
          SizedBox(height: isElderMode ? 32 : 24),
        ],
      ),
    );
  }

  Widget _buildSymptomTag(String label, Color color, bool isElderMode) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isElderMode ? 14 : 10,
        vertical: isElderMode ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: isElderMode ? 16 : 13,
          color: color,
          fontWeight: FontWeight.w500,
        ),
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
                  _buildSeverityOption(context, '轻微', 'mild', Colors.green, selectedSeverity,
                      (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '中等', 'moderate', Colors.orange, selectedSeverity,
                      (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '严重', 'severe', Colors.red, selectedSeverity,
                      (val) => setState(() => selectedSeverity = val!)),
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
                  border: const OutlineInputBorder(),
                ),
              ),
              SizedBox(height: isElderMode ? 32 : 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isElderMode ? '症状记录已保存' : '已保存'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                  textStyle: TextStyle(fontSize: isElderMode ? 20 : 18),
                ),
                child: const Text('保存记录'),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeverityOption(
      BuildContext context, String label, String value, Color color, String selected, Function(String?) onChanged) {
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

class _MedicationPhaseTab extends StatefulWidget {
  const _MedicationPhaseTab();

  @override
  State<_MedicationPhaseTab> createState() => _MedicationPhaseTabState();
}

class _MedicationPhaseTabState extends State<_MedicationPhaseTab> {
  int _selectedPhaseIndex = 0;

  final List<MedicationPhase> _phases = const [
    MedicationPhase(
      name: '术后急性期',
      duration: '术后1-3天',
      icon: Icons.local_hospital,
      color: Colors.red,
      medications: [
        MedicationInfo(name: '头孢类抗生素', dosage: '1g/次', frequency: '每日2次', purpose: '预防感染', notes: '饭后服用，可能有胃肠道反应'),
        MedicationInfo(name: '布洛芬缓释胶囊', dosage: '0.3g/次', frequency: '每日2次', purpose: '镇痛消炎', notes: '饭后服用，胃溃疡患者慎用'),
        MedicationInfo(name: '奥美拉唑肠溶胶囊', dosage: '20mg/次', frequency: '每日1次', purpose: '保护胃黏膜', notes: '晨起空腹服用'),
      ],
    ),
    MedicationPhase(
      name: '恢复期',
      duration: '术后4-14天',
      icon: Icons.favorite_outline,
      color: Colors.orange,
      medications: [
        MedicationInfo(name: '阿莫西林胶囊', dosage: '0.5g/次', frequency: '每日3次', purpose: '抗感染', notes: '饭后服用，需完成整个疗程'),
        MedicationInfo(name: '塞来昔布', dosage: '0.2g/次', frequency: '每日1-2次', purpose: '止痛消炎', notes: '疼痛减轻后可减量'),
        MedicationInfo(name: '维生素C', dosage: '0.1g/次', frequency: '每日3次', purpose: '促进伤口愈合', notes: '可随餐服用'),
      ],
    ),
    MedicationPhase(
      name: '康复期',
      duration: '术后15-90天',
      icon: Icons.spa_outlined,
      color: Colors.green,
      medications: [
        MedicationInfo(name: '钙片', dosage: '600mg/次', frequency: '每日1-2次', purpose: '补充钙质', notes: '饭后服用，配合维生素D'),
        MedicationInfo(name: '维生素D3', dosage: '400IU/次', frequency: '每日1次', purpose: '促进钙吸收', notes: '饭后服用效果更佳'),
        MedicationInfo(name: '甲钴胺片', dosage: '0.5mg/次', frequency: '每日3次', purpose: '营养神经', notes: '可长期服用，无明显副作用'),
      ],
    ),
    MedicationPhase(
      name: '维持期',
      duration: '术后3个月后',
      icon: Icons.eco_outlined,
      color: Colors.blue,
      medications: [
        MedicationInfo(name: '复合维生素', dosage: '1片/次', frequency: '每日1次', purpose: '均衡营养', notes: '早餐后服用'),
        MedicationInfo(name: '深海鱼油', dosage: '1000mg/次', frequency: '每日1-2次', purpose: '调节血脂', notes: '随餐服用，出血性疾病禁用'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final currentPhase = _phases[_selectedPhaseIndex];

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
                            '用药指导',
                            style: TextStyle(
                              fontSize: isElderMode ? 22 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '按治疗阶段查看用药方案',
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
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 20 : 16),
          Text(
            '治疗阶段',
            style: TextStyle(
              fontSize: isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          SizedBox(
            height: isElderMode ? 100 : 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _phases.length,
              separatorBuilder: (_, __) => SizedBox(width: isElderMode ? 16 : 12),
              itemBuilder: (context, index) {
                final phase = _phases[index];
                final isSelected = _selectedPhaseIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPhaseIndex = index),
                  child: Container(
                    width: isElderMode ? 160 : 120,
                    padding: EdgeInsets.all(isElderMode ? 16 : 12),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [phase.color, phase.color.withValues(alpha: 0.7)],
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                      border: Border.all(
                        color: isSelected ? phase.color : Colors.grey[200]!,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: phase.color.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          phase.icon,
                          color: isSelected ? Colors.white : phase.color,
                          size: isElderMode ? 32 : 24,
                        ),
                        SizedBox(height: isElderMode ? 8 : 4),
                        Text(
                          phase.name,
                          style: TextStyle(
                            fontSize: isElderMode ? 16 : 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(height: isElderMode ? 4 : 2),
                        Text(
                          phase.duration,
                          style: TextStyle(
                            fontSize: isElderMode ? 13 : 10,
                            color: isSelected ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isElderMode ? 16 : 12,
              vertical: isElderMode ? 12 : 8,
            ),
            decoration: BoxDecoration(
              color: currentPhase.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              border: Border.all(color: currentPhase.color.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: currentPhase.color, size: isElderMode ? 28 : 22),
                SizedBox(width: isElderMode ? 12 : 8),
                Expanded(
                  child: Text(
                    '${currentPhase.name}（${currentPhase.duration}）共${currentPhase.medications.length}种药物',
                    style: TextStyle(
                      fontSize: isElderMode ? 16 : 13,
                      color: currentPhase.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 16 : 12),
          ...currentPhase.medications.asMap().entries.map((entry) {
            final index = entry.key;
            final med = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
              child: _MedicationCard(
                index: index + 1,
                medication: med,
                isElderMode: isElderMode,
              ),
            );
          }),
          SizedBox(height: isElderMode ? 16 : 12),
          Container(
            padding: EdgeInsets.all(isElderMode ? 16 : 12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.amber[700], size: isElderMode ? 28 : 22),
                SizedBox(width: isElderMode ? 12 : 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '重要提醒',
                        style: TextStyle(
                          fontSize: isElderMode ? 17 : 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber[800],
                        ),
                      ),
                      SizedBox(height: isElderMode ? 6 : 4),
                      Text(
                        '以上用药方案仅供参考，具体用药请遵医嘱。如有不适，请及时咨询医生或药师。',
                        style: TextStyle(
                          fontSize: isElderMode ? 15 : 12,
                          color: Colors.amber[800],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MedicationPhase {
  final String name;
  final String duration;
  final IconData icon;
  final Color color;
  final List<MedicationInfo> medications;

  const MedicationPhase({
    required this.name,
    required this.duration,
    required this.icon,
    required this.color,
    required this.medications,
  });
}

class MedicationInfo {
  final String name;
  final String dosage;
  final String frequency;
  final String purpose;
  final String notes;

  const MedicationInfo({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.purpose,
    required this.notes,
  });
}

class _MedicationCard extends StatelessWidget {
  final int index;
  final MedicationInfo medication;
  final bool isElderMode;

  const _MedicationCard({
    required this.index,
    required this.medication,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      isElderMode: isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: isElderMode ? 40 : 32,
                height: isElderMode ? 40 : 32,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 14,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: isElderMode ? 14 : 10),
              Expanded(
                child: Text(
                  medication.name,
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isElderMode ? 12 : 8,
                  vertical: isElderMode ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Text(
                  medication.purpose,
                  style: TextStyle(
                    fontSize: isElderMode ? 15 : 11,
                    color: Colors.green[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 16 : 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.medication_outlined,
                  label: '剂量',
                  value: medication.dosage,
                  isElderMode: isElderMode,
                ),
              ),
              SizedBox(width: isElderMode ? 16 : 12),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.schedule,
                  label: '频次',
                  value: medication.frequency,
                  isElderMode: isElderMode,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 14 : 10),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isElderMode ? 12 : 10),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(isElderMode ? 12 : 10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber[700], size: isElderMode ? 22 : 18),
                SizedBox(width: isElderMode ? 10 : 6),
                Expanded(
                  child: Text(
                    medication.notes,
                    style: TextStyle(
                      fontSize: isElderMode ? 15 : 12,
                      color: Colors.amber[800],
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isElderMode,
  }) {
    return Row(
      children: [
        Icon(icon, size: isElderMode ? 22 : 18, color: Colors.grey[600]),
        SizedBox(width: isElderMode ? 8 : 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isElderMode ? 13 : 11,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isElderMode ? 16 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}



class _MedicalReportTab extends StatelessWidget {
  const _MedicalReportTab();

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final reportProvider = context.watch<ReportProvider>();
    final isElderMode = modeProvider.isElderMode;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportUploader(
            onUpload: (file, type) => _handleReportUpload(context, file, type),
            isElderMode: isElderMode,
          ),
          SizedBox(height: isElderMode ? 24 : 16),
          if (reportProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (reportProvider.reports.isEmpty)
            ReportEmptyState(
              isElderMode: isElderMode,
            )
          else
            ..._buildReportList(context, reportProvider.reports, isElderMode),
        ],
      ),
    );
  }

  List<Widget> _buildReportList(BuildContext context, List<MedicalReport> reports, bool isElderMode) {
    final sortedReports = List.from(reports)..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

    return [
      Text(
        '报告列表',
        style: TextStyle(
          fontSize: isElderMode ? 20 : 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: isElderMode ? 12 : 8),
      ...sortedReports.map((report) => _ReportCard(
            report: report,
            isElderMode: isElderMode,
            onTap: () => _navigateToDetail(context, report),
          )),
    ];
  }

  void _handleReportUpload(BuildContext context, PlatformFile file, ReportType type) {
    context.read<ReportProvider>().uploadReport(file, type);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('正在上传并分析报告...')),
    );
  }

  void _navigateToDetail(BuildContext context, MedicalReport report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailScreen(report: report),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final MedicalReport report;
  final bool isElderMode;
  final VoidCallback onTap;

  const _ReportCard({
    required this.report,
    required this.isElderMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 4),
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
          child: Padding(
            padding: EdgeInsets.all(isElderMode ? 20 : 16),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isElderMode ? 16 : 12),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                  ),
                  child: Text(
                    report.type.icon,
                    style: TextStyle(fontSize: isElderMode ? 32 : 24),
                  ),
                ),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.fileName,
                        style: TextStyle(
                          fontSize: isElderMode ? 18 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isElderMode ? 8 : 6,
                              vertical: isElderMode ? 4 : 2,
                            ),
                            decoration: BoxDecoration(
                              color: report.status.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              report.status.label,
                              style: TextStyle(
                                fontSize: isElderMode ? 14 : 12,
                                color: report.status.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: isElderMode ? 8 : 4),
                          Text(
                            report.type.label,
                            style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
