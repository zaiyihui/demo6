import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/symptom_provider.dart';
import '../../providers/medication_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/report_uploader.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/risk_warning.dart';
import '../../utils/responsive_utils.dart';
import '../../models/symptom.dart';
import '../../models/medical_report.dart';
import '../../models/medication.dart';
import '../../config/theme.dart';
import '../../utils/file_utils.dart';
import '../../utils/color_utils.dart';
import 'report_detail_screen.dart';
import '../patient_guidance/patient_guidance_screen.dart' show PatientGuidanceScreen;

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
      if (mounted) {
        context.read<ReportProvider>().loadReports();
      }
    });
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      switch (_tabController.index) {
        case 0:
          context.read<SymptomProvider>().loadSymptoms();
          break;
        case 1:
          context.read<MedicationProvider>().loadMedications();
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
        decoration: isElderMode ? null : const BoxDecoration(gradient: AppGradients.recordBackground),
        color: isElderMode ? AppColors.backgroundLight : null,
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
              border: Border.all(color: ColorUtils.withAlpha(AppColors.dangerRed, 0.4)),
              boxShadow: [
                BoxShadow(
                  color: ColorUtils.withAlpha(AppColors.dangerRed, 0.15),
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
                              builder: (_) => PatientGuidanceScreen(isElderMode: isElderMode),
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
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          MedicalDisclaimer(isElderMode: isElderMode),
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
    final symptomProvider = context.read<SymptomProvider>();
    final isElderMode = modeProvider.isElderMode;
    SymptomSeverity selectedSeverity = SymptomSeverity.mild;
    final descriptionController = TextEditingController();
    bool isSaving = false;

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
                  _buildSeverityOption(context, '轻微', SymptomSeverity.mild, Colors.green, selectedSeverity,
                      (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '中等', SymptomSeverity.moderate, Colors.orange, selectedSeverity,
                      (val) => setState(() => selectedSeverity = val!)),
                  SizedBox(width: isElderMode ? 16 : 12),
                  _buildSeverityOption(context, '严重', SymptomSeverity.severe, Colors.red, selectedSeverity,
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
                controller: descriptionController,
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
                onPressed: isSaving
                    ? null
                    : () async {
                        if (presetSymptom == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isElderMode ? '请先选择一个症状' : '请选择症状'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }
                        setState(() => isSaving = true);
                        try {
                          final now = DateTime.now();
                          final symptomRecord = SymptomRecord(
                            id: 0,
                            userId: 1,
                            symptom: presetSymptom,
                            description: descriptionController.text.trim(),
                            severity: selectedSeverity,
                            occurredAt: now,
                            createdAt: now,
                          );
                          await symptomProvider.addSymptom(symptomRecord);
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isElderMode ? '症状记录已保存' : '已保存'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isElderMode ? '保存失败，请重试' : '保存失败'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } finally {
                          if (context.mounted) {
                            setState(() => isSaving = false);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                  textStyle: TextStyle(fontSize: isElderMode ? 20 : 18),
                ),
                child: isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('保存记录'),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeverityOption(BuildContext context, String label, SymptomSeverity value, Color color,
      SymptomSeverity selected, Function(SymptomSeverity?) onChanged) {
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

  final List<TreatmentPhaseItem> _phaseItems = const [
    TreatmentPhaseItem(
      phase: TreatmentPhase.preoperative,
      name: '术前准备',
      duration: '手术前',
      icon: Icons.local_hospital,
      color: Colors.blue,
    ),
    TreatmentPhaseItem(
      phase: TreatmentPhase.postoperative,
      name: '术后恢复',
      duration: '术后1-14天',
      icon: Icons.favorite_outline,
      color: Colors.red,
    ),
    TreatmentPhaseItem(
      phase: TreatmentPhase.rehabilitation,
      name: '康复训练',
      duration: '术后15-90天',
      icon: Icons.spa_outlined,
      color: Colors.orange,
    ),
    TreatmentPhaseItem(
      phase: TreatmentPhase.maintenance,
      name: '维持治疗',
      duration: '术后3个月后',
      icon: Icons.eco_outlined,
      color: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;
    final medicationProvider = context.watch<MedicationProvider>();
    final currentPhaseItem = _phaseItems[_selectedPhaseIndex];

    final phaseMedications =
        medicationProvider.medications.where((m) => m.treatmentPhase == currentPhaseItem.phase).toList();

    return RefreshIndicator(
      onRefresh: () => medicationProvider.loadMedications(),
      child: SingleChildScrollView(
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
                              '我的用药',
                              style: TextStyle(
                                fontSize: isElderMode ? 22 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '共${medicationProvider.medications.length}种药物',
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
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _phaseItems.length,
                separatorBuilder: (_, __) => SizedBox(width: isElderMode ? 16 : 12),
                itemBuilder: (context, index) {
                  final phaseItem = _phaseItems[index];
                  final isSelected = _selectedPhaseIndex == index;
                  final count = medicationProvider.medications.where((m) => m.treatmentPhase == phaseItem.phase).length;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedPhaseIndex = index),
                    child: Container(
                      width: isElderMode ? 160 : 120,
                      padding: EdgeInsets.all(isElderMode ? 16 : 12),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [phaseItem.color, phaseItem.color.withValues(alpha: 0.7)],
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                        border: Border.all(
                          color: isSelected ? phaseItem.color : Colors.grey[200]!,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: phaseItem.color.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            phaseItem.icon,
                            color: isSelected ? Colors.white : phaseItem.color,
                            size: isElderMode ? 32 : 24,
                          ),
                          SizedBox(height: isElderMode ? 8 : 4),
                          Text(
                            phaseItem.name,
                            style: TextStyle(
                              fontSize: isElderMode ? 16 : 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: isElderMode ? 4 : 2),
                          Text(
                            '${phaseItem.duration} · $count种',
                            style: TextStyle(
                              fontSize: isElderMode ? 13 : 10,
                              color: isSelected ? Colors.white70 : Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            if (medicationProvider.isLoading)
              Center(
                child: CircularProgressIndicator(
                  strokeWidth: isElderMode ? 3 : 2,
                ),
              )
            else if (phaseMedications.isEmpty)
              EmptyStateWidget(
                icon: Icons.medication_outlined,
                title: '暂无用药记录',
                description: '点击下方按钮添加用药',
                isElderMode: isElderMode,
              )
            else ...[
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isElderMode ? 16 : 12,
                  vertical: isElderMode ? 12 : 8,
                ),
                decoration: BoxDecoration(
                  color: currentPhaseItem.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                  border: Border.all(color: currentPhaseItem.color.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: currentPhaseItem.color, size: isElderMode ? 28 : 22),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Expanded(
                      child: Text(
                        '${currentPhaseItem.name}（${currentPhaseItem.duration}）共${phaseMedications.length}种药物',
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 13,
                          color: currentPhaseItem.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isElderMode ? 16 : 12),
              ...phaseMedications.asMap().entries.map((entry) {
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
            ],
            SizedBox(height: isElderMode ? 16 : 12),
            MedicationRiskWarning(isElderMode: isElderMode),
            SizedBox(height: ResponsiveUtils.getSpacing(context)),
            MedicalDisclaimer(isElderMode: isElderMode),
          ],
        ),
      ),
    );
  }
}

class TreatmentPhaseItem {
  final TreatmentPhase phase;
  final String name;
  final String duration;
  final IconData icon;
  final Color color;

  const TreatmentPhaseItem({
    required this.phase,
    required this.name,
    required this.duration,
    required this.icon,
    required this.color,
  });
}

class _MedicationCard extends StatelessWidget {
  final int index;
  final Medication medication;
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isElderMode ? 12 : 8,
                  vertical: isElderMode ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.medicationPink.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Text(
                  medication.usageTypeName,
                  style: TextStyle(
                    fontSize: isElderMode ? 15 : 11,
                    color: AppColors.medicationPink,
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
          _buildInfoItem(
            icon: Icons.calendar_today_outlined,
            label: '周期',
            value:
                '${medication.startDate.month}/${medication.startDate.day} - ${medication.endDate.month}/${medication.endDate.day}',
            isElderMode: isElderMode,
          ),
          SizedBox(height: isElderMode ? 14 : 10),
          if (medication.reminderTimes.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(isElderMode ? 12 : 10),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(isElderMode ? 12 : 10),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notifications_outlined, color: Colors.blue[700], size: isElderMode ? 22 : 18),
                  SizedBox(width: isElderMode ? 10 : 6),
                  Expanded(
                    child: Text(
                      '提醒时间: ${medication.reminderTimes.join(', ')}',
                      style: TextStyle(
                        fontSize: isElderMode ? 15 : 12,
                        color: Colors.blue[800],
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
      padding: EdgeInsets.all(ResponsiveUtils.getPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportUploader(
            onUpload: (file, type) => _handleReportUpload(context, file, type),
            isElderMode: isElderMode,
          ),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          if (reportProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (reportProvider.reports.isEmpty)
            ReportEmptyState(
              isElderMode: isElderMode,
            )
          else
            ..._buildReportList(context, reportProvider.reports, isElderMode),
          SizedBox(height: ResponsiveUtils.getSpacing(context)),
          CautionTip(
            tip: '报告分析结果仅供参考，请以医生诊断为准。上传报告时请注意保护个人隐私信息。',
            isElderMode: isElderMode,
          ),
          SizedBox(height: isElderMode ? 24 : 16),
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
