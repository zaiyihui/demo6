import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/patient_guidance_service.dart';
import '../../providers/medical_case_provider.dart';
import '../../providers/symptom_provider.dart';
import '../../providers/health_data_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../config/theme.dart';
import '../../models/complication.dart';
import '../../models/rehabilitation_info.dart';
import '../../services/taboo_service.dart';
import '../../services/complication_service.dart';

class PatientGuidanceScreen extends StatefulWidget {
  final bool isElderMode;

  const PatientGuidanceScreen({super.key, required this.isElderMode});

  @override
  State<PatientGuidanceScreen> createState() => _PatientGuidanceScreenState();
}

class _PatientGuidanceScreenState extends State<PatientGuidanceScreen> {
  Disease? _selectedDisease;
  List<String> _selectedSymptoms = [];
  bool _isAnalyzing = false;
  ComplicationAnalysisResult? _analysisResult;

  final List<String> _commonSymptoms = [
    '发热', '疼痛', '肿胀', '红肿', '渗液', '麻木', '乏力', '头晕',
    '呼吸困难', '心悸', '恶心', '呕吐', '关节僵硬', '活动受限',
    '皮肤发红', '皮肤温度升高', '肢体肿胀', '疼痛加剧', '胸闷', '胸痛',
    '咳嗽', '咳痰', '头痛', '意识模糊', '出冷汗',
  ];

  final Map<String, bool> _expandedSections = {
    'analysis': false,
    'surgery': true,
    'disease': true,
    'diet': true,
    'rehab': true,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  Future<void> _initData() async {
    try {
      final medicalCaseProvider = Provider.of<MedicalCaseProvider>(context, listen: false);
      final symptomProvider = Provider.of<SymptomProvider>(context, listen: false);
      final healthDataProvider = Provider.of<HealthDataProvider>(context, listen: false);

      await medicalCaseProvider.loadAllData();
      await symptomProvider.loadSymptoms();

      final recentSymptoms = symptomProvider.symptoms
          .where((s) => s.occurredAt.isAfter(DateTime.now().subtract(const Duration(days: 7))))
          .map((s) => s.symptom)
          .toList();

      await healthDataProvider.loadAllData(
        medicalCaseProvider.surgeryHistory.isNotEmpty ? medicalCaseProvider.surgeryHistory : null,
        medicalCaseProvider.diseaseHistory.isNotEmpty ? medicalCaseProvider.diseaseHistory : null,
        recentSymptoms.isNotEmpty ? recentSymptoms : null,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('数据加载失败，请稍后重试'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleSection(String section) {
    setState(() {
      _expandedSections[section] = !(_expandedSections[section] ?? true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthDataProvider>(
      builder: (context, healthDataProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text('健康指导', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _initData(),
              ),
            ],
          ),
          body: healthDataProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildMainContent(healthDataProvider),
        );
      },
    );
  }

  Widget _buildMainContent(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _initData(),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRiskLevelCard(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildSmartAlertsCard(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildSymptomCheckSection(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            if (_analysisResult != null)
              _buildAnalysisResultSection(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildSurgeryGuidanceSection(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildDiseaseGuidanceSection(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildDietGuidanceSection(healthDataProvider),
            SizedBox(height: widget.isElderMode ? 24 : 16),
            _buildRehabilitationTipsSection(healthDataProvider),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.file_copy, size: widget.isElderMode ? 80 : 60, color: Colors.grey[300]),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          Text(
            '暂无病例数据',
            style: TextStyle(fontSize: widget.isElderMode ? 20 : 16, color: Colors.grey[500]),
          ),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          Text(
            '请先在病案中心添加您的病历信息',
            style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskLevelCard(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null) return const SizedBox.shrink();
    final riskLevel = healthDataProvider.guidanceResult!.overallRiskLevel;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: riskLevel.color.withValues(alpha: 0.3),
      child: Padding(
        padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(widget.isElderMode ? 14 : 10),
              decoration: BoxDecoration(
                color: riskLevel.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12),
              ),
              child: Text(riskLevel.icon, style: TextStyle(fontSize: widget.isElderMode ? 32 : 24)),
            ),
            SizedBox(width: widget.isElderMode ? 16 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('整体风险评估', style: TextStyle(fontSize: widget.isElderMode ? 16 : 13, color: Colors.grey[500])),
                  const SizedBox(height: 4),
                  Text(riskLevel.label, style: TextStyle(fontSize: widget.isElderMode ? 24 : 20, fontWeight: FontWeight.bold, color: riskLevel.color)),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: widget.isElderMode ? 16 : 12, vertical: widget.isElderMode ? 8 : 6),
              decoration: BoxDecoration(
                color: riskLevel.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8),
              ),
              child: Text(_getRiskLevelDescription(riskLevel), style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: riskLevel.color)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartAlertsCard(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.smartAlerts.isEmpty && !healthDataProvider.isLoading) return const SizedBox.shrink();

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: AppColors.warningOrange.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning, color: Colors.orange, size: 24),
              SizedBox(width: widget.isElderMode ? 12 : 8),
              Text('智能风险提示', style: TextStyle(fontSize: widget.isElderMode ? 20 : 16, fontWeight: FontWeight.bold, color: AppColors.warningOrange)),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          if (healthDataProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (healthDataProvider.smartAlerts.isNotEmpty)
            ...healthDataProvider.smartAlerts.map((alert) => _buildAlertItem(alert))
          else
            Padding(
              padding: EdgeInsets.only(bottom: widget.isElderMode ? 8 : 4),
              child: Text('暂无风险提示，您可以选择症状进行自查', style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: Colors.grey[600])),
            ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(ComplicationInfo alert) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isElderMode ? 12 : 8),
      child: Container(
        padding: EdgeInsets.all(widget.isElderMode ? 14 : 10),
        decoration: BoxDecoration(color: alert.riskLevel.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10), border: Border.all(color: alert.riskLevel.color.withValues(alpha: 0.2))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(alert.riskLevel.icon, style: TextStyle(fontSize: widget.isElderMode ? 20 : 16)),
                SizedBox(width: widget.isElderMode ? 10 : 6),
                Expanded(child: Text(alert.name, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold, color: alert.riskLevel.color))),
                if (alert.onsetTime.isNotEmpty) Text(alert.onsetTime, style: TextStyle(fontSize: widget.isElderMode ? 13 : 11, color: Colors.grey[500])),
              ],
            ),
            SizedBox(height: widget.isElderMode ? 6 : 4),
            Text(alert.description, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[700])),
            SizedBox(height: widget.isElderMode ? 8 : 6),
            Wrap(spacing: 6, children: alert.clinicalManifestations.take(3).map((m) => Chip(label: Text(m, style: TextStyle(fontSize: widget.isElderMode ? 12 : 11)))).toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomCheckSection(HealthDataProvider healthDataProvider) {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: AppColors.accentBlue.withValues(alpha: 0.2),
      child: Padding(
        padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.search, color: AppColors.accentBlue, size: 24),
                SizedBox(width: widget.isElderMode ? 12 : 8),
                Text('症状自查', style: TextStyle(fontSize: widget.isElderMode ? 20 : 16, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: widget.isElderMode ? 16 : 12),
            Text('选择手术/疾病类型', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600)),
            SizedBox(height: widget.isElderMode ? 10 : 8),
            Wrap(
              spacing: widget.isElderMode ? 10 : 8,
              runSpacing: widget.isElderMode ? 10 : 8,
              children: ComplicationService.diseases.map((disease) {
                final isSelected = _selectedDisease?.id == disease.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDisease = isSelected ? null : disease),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: widget.isElderMode ? 16 : 12, vertical: widget.isElderMode ? 12 : 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue[100] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
                      border: Border.all(color: isSelected ? Colors.blue : Colors.transparent),
                    ),
                    child: Column(children: [Text(disease.icon, style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)), const SizedBox(height: 4), Text(disease.name, style: TextStyle(fontSize: widget.isElderMode ? 13 : 12))]),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: widget.isElderMode ? 16 : 12),
            Text('选择您当前的症状', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600)),
            SizedBox(height: widget.isElderMode ? 10 : 8),
            Wrap(
              spacing: widget.isElderMode ? 8 : 6,
              runSpacing: widget.isElderMode ? 8 : 6,
              children: _commonSymptoms.map((symptom) {
                final isSelected = _selectedSymptoms.contains(symptom);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (isSelected) {
                      _selectedSymptoms.remove(symptom);
                      healthDataProvider.removeActiveSymptom(symptom);
                    } else {
                      _selectedSymptoms.add(symptom);
                      healthDataProvider.addActiveSymptom(symptom);
                    }
                  }),
                  child: Chip(
                    label: Text(symptom, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12)),
                    backgroundColor: isSelected ? AppColors.accentBlue.withValues(alpha: 0.2) : Colors.grey[100],
                    labelStyle: TextStyle(color: isSelected ? AppColors.accentBlue : Colors.grey[700]),
                    side: BorderSide(color: isSelected ? AppColors.accentBlue : Colors.transparent),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: widget.isElderMode ? 20 : 16),
            Center(
              child: ElevatedButton(
                onPressed: _selectedDisease != null && _selectedSymptoms.isNotEmpty && !_isAnalyzing
                    ? _analyzeComplications
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: widget.isElderMode ? 40 : 32, vertical: widget.isElderMode ? 18 : 14),
                  textStyle: TextStyle(fontSize: widget.isElderMode ? 18 : 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12)),
                ),
                child: _isAnalyzing ? const CircularProgressIndicator(color: Colors.white) : const Text('开始分析'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _analyzeComplications() async {
    if (!mounted) return;
    setState(() => _isAnalyzing = true);

    try {
      final medicalCaseProvider = Provider.of<MedicalCaseProvider>(context, listen: false);
      final healthDataProvider = Provider.of<HealthDataProvider>(context, listen: false);
      final result = await ComplicationService.analyzeComplications(
        disease: _selectedDisease!,
        selectedSymptoms: _selectedSymptoms,
        surgeryHistory: medicalCaseProvider.surgeryHistory.isNotEmpty ? medicalCaseProvider.surgeryHistory : null,
        diseaseHistory: medicalCaseProvider.diseaseHistory.isNotEmpty ? medicalCaseProvider.diseaseHistory : null,
      );

      if (!mounted) return;
      setState(() {
        _analysisResult = result;
        _isAnalyzing = false;
        _expandedSections['analysis'] = true;
      });

      healthDataProvider.setActiveSymptoms(_selectedSymptoms);
      await healthDataProvider.refreshGuidance(
        medicalCaseProvider.surgeryHistory.isNotEmpty ? medicalCaseProvider.surgeryHistory : null,
        medicalCaseProvider.diseaseHistory.isNotEmpty ? medicalCaseProvider.diseaseHistory : null,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Widget _buildAnalysisResultSection(HealthDataProvider healthDataProvider) {
    if (_analysisResult == null) return const SizedBox.shrink();
    final result = _analysisResult!;
    final isExpanded = _expandedSections['analysis'] ?? true;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: Colors.blue.withValues(alpha: 0.2),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleSection('analysis'),
            child: Padding(
              padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
              child: Row(
                children: [
                  Text('📊', style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                  SizedBox(width: widget.isElderMode ? 10 : 8),
                  Text('分析结果', style: TextStyle(fontSize: widget.isElderMode ? 18 : 15, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(widget.isElderMode ? 16 : 12, 0, widget.isElderMode ? 16 : 12, widget.isElderMode ? 16 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildConfidenceCard(result.confidence),
                  SizedBox(height: widget.isElderMode ? 16 : 12),
                  _buildRiskAssessment(result),
                  SizedBox(height: widget.isElderMode ? 16 : 12),
                  _buildComplicationsList(result.complications),
                  SizedBox(height: widget.isElderMode ? 16 : 12),
                  _buildRecommendations(result.recommendations),
                  SizedBox(height: widget.isElderMode ? 16 : 12),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() {
                        _analysisResult = null;
                        _selectedSymptoms = [];
                        healthDataProvider.clearActiveSymptoms();
                      }),
                      child: Text('重新检查', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildConfidenceCard(double confidence) {
    return Container(
      padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: confidence > 0.7 ? Colors.green[50] : confidence > 0.4 ? Colors.orange[50] : Colors.grey[50],
        borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
      ),
      child: Column(children: [
        Text('分析置信度', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
        SizedBox(height: widget.isElderMode ? 12 : 8),
        Text('${(confidence * 100).round()}%', style: TextStyle(fontSize: widget.isElderMode ? 36 : 28, fontWeight: FontWeight.bold, color: confidence > 0.7 ? AppColors.primaryGreen : confidence > 0.4 ? AppColors.warningOrange : Colors.grey)),
        SizedBox(height: widget.isElderMode ? 12 : 8),
        ClipRRect(borderRadius: BorderRadius.circular(widget.isElderMode ? 8 : 6), child: LinearProgressIndicator(value: confidence, minHeight: widget.isElderMode ? 12 : 8)),
      ]),
    );
  }

  Widget _buildRiskAssessment(ComplicationAnalysisResult result) {
    final riskLevel = _stringToRiskLevel(result.overallRisk ?? '低风险');
    return Container(
      padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
      decoration: BoxDecoration(color: riskLevel.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10), border: Border.all(color: riskLevel.color.withValues(alpha: 0.2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('风险评估', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold, color: riskLevel.color)),
        SizedBox(height: widget.isElderMode ? 8 : 6),
        Text(result.overallRiskAssessment, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13)),
      ]),
    );
  }

  Widget _buildComplicationsList(List<ComplicationInfo> complications) {
    if (complications.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('可能的并发症', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
      SizedBox(height: widget.isElderMode ? 10 : 8),
      ...complications.map((comp) => _buildComplicationItem(comp)),
    ]);
  }

  Widget _buildRecommendations(List<String> recommendations) {
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('医生建议', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
      SizedBox(height: widget.isElderMode ? 10 : 8),
      ...recommendations.map((rec) => _buildAdviceItem(rec)),
    ]);
  }

  Widget _buildSurgeryGuidanceSection(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null || healthDataProvider.guidanceResult!.surgeryGuidance.isEmpty) {
      return const SizedBox.shrink();
    }

    final isExpanded = _expandedSections['surgery'] ?? true;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: Colors.blue.withValues(alpha: 0.15),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleSection('surgery'),
            child: Padding(
              padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
              child: Row(
                children: [
                  Text('🦴', style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                  SizedBox(width: widget.isElderMode ? 10 : 8),
                  Text('手术指导', style: TextStyle(fontSize: widget.isElderMode ? 18 : 15, fontWeight: FontWeight.bold)),
                  SizedBox(width: widget.isElderMode ? 8 : 6),
                  Text('(${healthDataProvider.guidanceResult!.surgeryGuidance.length})', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                  const Spacer(),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (isExpanded)
            ...healthDataProvider.guidanceResult!.surgeryGuidance.map((surgery) => _buildSurgeryCard(surgery)),
        ],
      ),
    );
  }

  Widget _buildSurgeryCard(SurgeryGuidance surgery) {
    return Padding(
      padding: EdgeInsets.fromLTRB(widget.isElderMode ? 16 : 12, 0, widget.isElderMode ? 16 : 12, widget.isElderMode ? 16 : 12),
      child: Container(
        padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(surgery.surgeryName, style: TextStyle(fontSize: widget.isElderMode ? 17 : 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('手术日期：${surgery.surgeryDate} · 术后第 ${surgery.daysSinceSurgery} 天', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: widget.isElderMode ? 12 : 8, vertical: widget.isElderMode ? 6 : 4),
                  decoration: BoxDecoration(color: AppColors.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(widget.isElderMode ? 10 : 6)),
                  child: Text(surgery.recoveryPhase, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: AppColors.primaryGreen)),
                ),
              ],
            ),
            SizedBox(height: widget.isElderMode ? 12 : 8),
            Text(surgery.recoveryPhaseDescription, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: Colors.grey[600])),
            SizedBox(height: widget.isElderMode ? 12 : 8),
            _buildSymptomsToWatch(surgery.symptomsToWatch),
            SizedBox(height: widget.isElderMode ? 12 : 8),
            _buildPrecautions(surgery.precautions),
            if (surgery.complications.isNotEmpty) ...[
              SizedBox(height: widget.isElderMode ? 12 : 8),
              _buildComplications(surgery.complications),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseGuidanceSection(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null || healthDataProvider.guidanceResult!.diseaseGuidance.isEmpty) {
      return const SizedBox.shrink();
    }

    final isExpanded = _expandedSections['disease'] ?? true;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: Colors.green.withValues(alpha: 0.15),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleSection('disease'),
            child: Padding(
              padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
              child: Row(
                children: [
                  Text('🩺', style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                  SizedBox(width: widget.isElderMode ? 10 : 8),
                  Text('疾病管理', style: TextStyle(fontSize: widget.isElderMode ? 18 : 15, fontWeight: FontWeight.bold)),
                  SizedBox(width: widget.isElderMode ? 8 : 6),
                  Text('(${healthDataProvider.guidanceResult!.diseaseGuidance.length})', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                  const Spacer(),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (isExpanded)
            ...healthDataProvider.guidanceResult!.diseaseGuidance.map((disease) => _buildDiseaseCard(disease)),
        ],
      ),
    );
  }

  Widget _buildDiseaseCard(DiseaseGuidance disease) {
    return Padding(
      padding: EdgeInsets.fromLTRB(widget.isElderMode ? 16 : 12, 0, widget.isElderMode ? 16 : 12, widget.isElderMode ? 16 : 12),
      child: Container(
        padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(disease.diseaseName, style: TextStyle(fontSize: widget.isElderMode ? 17 : 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${disease.diseaseTypeLabel} · ${disease.diagnosisDate}诊断', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
                if (disease.isActive)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: widget.isElderMode ? 12 : 8, vertical: widget.isElderMode ? 6 : 4),
                    decoration: BoxDecoration(color: AppColors.warningOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(widget.isElderMode ? 10 : 6)),
                    child: Text('治疗中', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: AppColors.warningOrange)),
                  ),
              ],
            ),
            if (disease.treatmentPlan != null && disease.treatmentPlan!.isNotEmpty) ...[
              SizedBox(height: widget.isElderMode ? 10 : 6),
              Text('治疗方案：${disease.treatmentPlan}', style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: Colors.grey[600])),
            ],
            SizedBox(height: widget.isElderMode ? 12 : 8),
            _buildSymptomsToWatch(disease.symptomsToWatch),
            SizedBox(height: widget.isElderMode ? 12 : 8),
            _buildPrecautions(disease.precautions),
          ],
        ),
      ),
    );
  }

  Widget _buildDietGuidanceSection(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null) return const SizedBox.shrink();
    final taboos = healthDataProvider.guidanceResult!.dietTaboos;

    final isExpanded = _expandedSections['diet'] ?? true;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: Colors.green.withValues(alpha: 0.2),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleSection('diet'),
            child: Padding(
              padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
              child: Row(
                children: [
                  Text('🍽️', style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                  SizedBox(width: widget.isElderMode ? 10 : 8),
                  Text('饮食指南', style: TextStyle(fontSize: widget.isElderMode ? 18 : 15, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(widget.isElderMode ? 16 : 12, 0, widget.isElderMode ? 16 : 12, widget.isElderMode ? 16 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (taboos.specificItems.isNotEmpty) ...[
                    Text('医嘱特别提醒', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600, color: Colors.red[700])),
                    SizedBox(height: widget.isElderMode ? 8 : 6),
                    Wrap(
                      spacing: widget.isElderMode ? 8 : 6,
                      runSpacing: widget.isElderMode ? 8 : 6,
                      children: taboos.specificItems.map((item) => _buildTabooChip(item, Colors.red, healthDataProvider)).toList(),
                    ),
                    SizedBox(height: widget.isElderMode ? 12 : 8),
                  ],
                  Text('饮食禁忌分类', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600)),
                  SizedBox(height: widget.isElderMode ? 8 : 6),
                  ...taboos.categories.map((category) => _buildTabooCategoryCard(category, healthDataProvider)),
                  if (taboos.exerciseLimits.isNotEmpty) ...[
                    SizedBox(height: widget.isElderMode ? 12 : 8),
                    Text('运动限制', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600, color: Colors.blue[700])),
                    SizedBox(height: widget.isElderMode ? 8 : 6),
                    ...taboos.exerciseLimits.map((limit) => _buildAdviceItem(limit)),
                  ],
                  if (taboos.advices.isNotEmpty) ...[
                    SizedBox(height: widget.isElderMode ? 12 : 8),
                    Text('饮食建议', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.w600, color: Colors.green[700])),
                    SizedBox(height: widget.isElderMode ? 8 : 6),
                    ...taboos.advices.map((advice) => _buildAdviceItem(advice.content)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRehabilitationTipsSection(HealthDataProvider healthDataProvider) {
    if (healthDataProvider.guidanceResult == null || healthDataProvider.guidanceResult!.rehabilitationTips.isEmpty) {
      return const SizedBox.shrink();
    }

    final isExpanded = _expandedSections['rehab'] ?? true;

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: Colors.purple.withValues(alpha: 0.15),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleSection('rehab'),
            child: Padding(
              padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
              child: Row(
                children: [
                  Text('🧘', style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                  SizedBox(width: widget.isElderMode ? 10 : 8),
                  Text('康复小贴士', style: TextStyle(fontSize: widget.isElderMode ? 18 : 15, fontWeight: FontWeight.bold)),
                  SizedBox(width: widget.isElderMode ? 8 : 6),
                  Text('(${healthDataProvider.guidanceResult!.rehabilitationTips.length})', style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500])),
                  const Spacer(),
                  Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (isExpanded)
            ...healthDataProvider.guidanceResult!.rehabilitationTips.map((tip) => _buildTipCard(tip)),
        ],
      ),
    );
  }

  Widget _buildTipCard(DailyRehabilitationInfo tip) {
    return Padding(
      padding: EdgeInsets.fromLTRB(widget.isElderMode ? 16 : 12, 0, widget.isElderMode ? 16 : 12, widget.isElderMode ? 12 : 8),
      child: Container(
        padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
        decoration: BoxDecoration(
          color: Color(tip.categoryColorValue).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
          border: Border.all(color: Color(tip.categoryColorValue).withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Text(tip.categoryEmoji, style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
            SizedBox(width: widget.isElderMode ? 12 : 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tip.title, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(tip.content, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[600])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabooCategoryCard(TabooCategory category, HealthDataProvider healthDataProvider) {
    return Container(
      padding: EdgeInsets.all(widget.isElderMode ? 14 : 10),
      margin: EdgeInsets.only(bottom: widget.isElderMode ? 10 : 6),
      decoration: BoxDecoration(color: category.color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(widget.isElderMode ? 10 : 8), border: Border.all(color: category.color.withValues(alpha: 0.15))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Text(category.icon, style: TextStyle(fontSize: widget.isElderMode ? 20 : 16)), SizedBox(width: widget.isElderMode ? 8 : 6), Text(category.name, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold, color: category.color))]),
          const SizedBox(height: 4),
          Text(category.description, style: TextStyle(fontSize: widget.isElderMode ? 12 : 11, color: Colors.grey[500])),
          SizedBox(height: widget.isElderMode ? 8 : 6),
          Wrap(spacing: widget.isElderMode ? 8 : 6, children: TabooService.getItemsForCategory(category.name).map((item) => _buildTabooItemChip(item, category.color, healthDataProvider)).toList()),
        ],
      ),
    );
  }

  Widget _buildTabooItemChip(String item, Color categoryColor, HealthDataProvider healthDataProvider) {
    final isRelated = healthDataProvider.hasSymptomMatch(item);
    final labelText = isRelated ? '💡$item' : item;

    return Chip(
      label: Text(labelText, style: TextStyle(fontSize: widget.isElderMode ? 13 : 11, fontWeight: isRelated ? FontWeight.bold : FontWeight.normal)),
      backgroundColor: isRelated ? Colors.orange.withValues(alpha: 0.15) : categoryColor.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: isRelated ? Colors.orange[700] : categoryColor),
      side: BorderSide(color: isRelated ? Colors.orange : Colors.transparent, width: isRelated ? 2 : 0),
    );
  }

  Widget _buildSymptomsToWatch(List<String> symptoms) {
    if (symptoms.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('需要关注的症状', style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.w600, color: Colors.orange[700])),
      SizedBox(height: widget.isElderMode ? 8 : 6),
      Wrap(spacing: widget.isElderMode ? 8 : 6, runSpacing: widget.isElderMode ? 8 : 6, children: symptoms.map((symptom) => _buildSymptomChip(symptom)).toList()),
    ]);
  }

  Widget _buildPrecautions(List<String> precautions) {
    if (precautions.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('注意事项', style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
      SizedBox(height: widget.isElderMode ? 8 : 6),
      ...precautions.map((precaution) => _buildRecommendationItem(precaution)),
    ]);
  }

  Widget _buildComplications(List<ComplicationInfo> complications) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('潜在并发症', style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.w600, color: Colors.red[700])),
      SizedBox(height: widget.isElderMode ? 8 : 6),
      ...complications.map((comp) => _buildComplicationItem(comp)),
    ]);
  }

  Widget _buildComplicationItem(ComplicationInfo comp) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isElderMode ? 10 : 6),
      child: Container(
        padding: EdgeInsets.all(widget.isElderMode ? 12 : 10),
        decoration: BoxDecoration(color: comp.riskLevel.color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 8), border: Border.all(color: comp.riskLevel.color.withValues(alpha: 0.2))),
        child: Column(children: [
          Row(children: [
            Text(comp.riskLevel.icon, style: TextStyle(fontSize: widget.isElderMode ? 18 : 14)),
            SizedBox(width: widget.isElderMode ? 8 : 6),
            Expanded(child: Text(comp.name, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold, color: comp.riskLevel.color))),
            if (comp.incidenceRateDisplay.isNotEmpty) Text('发生率: ${comp.incidenceRateDisplay}', style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.grey[500])),
          ]),
          SizedBox(height: widget.isElderMode ? 6 : 4),
          Text(comp.description, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[600])),
          SizedBox(height: widget.isElderMode ? 6 : 4),
          Text('发病时间: ${comp.onsetTime}', style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.grey[500])),
        ]),
      ),
    );
  }

  Widget _buildTabooChip(String text, Color color, HealthDataProvider healthDataProvider) {
    final isRelated = healthDataProvider.hasSymptomMatch(text);
    final labelText = isRelated ? '💡$text' : text;

    return Chip(
      label: Text(labelText, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, fontWeight: isRelated ? FontWeight.bold : FontWeight.normal)),
      backgroundColor: isRelated ? Colors.orange.withValues(alpha: 0.15) : color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: isRelated ? Colors.orange[700] : color),
      side: BorderSide(color: isRelated ? Colors.orange : color.withValues(alpha: 0.3), width: isRelated ? 2 : 1),
    );
  }

  Widget _buildSymptomChip(String text) {
    return Chip(label: Text(text, style: TextStyle(fontSize: widget.isElderMode ? 14 : 12)), backgroundColor: Colors.orange.withValues(alpha: 0.1), labelStyle: TextStyle(color: Colors.orange[700]), side: BorderSide(color: Colors.orange.withValues(alpha: 0.3)));
  }

  Widget _buildAdviceItem(String content) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.isElderMode ? 6 : 4),
      child: Row(children: [Icon(Icons.check_circle, color: Colors.green[600], size: widget.isElderMode ? 20 : 16), SizedBox(width: widget.isElderMode ? 10 : 8), Expanded(child: Text(content, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13)))]),
    );
  }

  Widget _buildRecommendationItem(String content) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.isElderMode ? 6 : 4),
      child: Row(children: [Icon(Icons.arrow_right, color: AppColors.accentBlue, size: widget.isElderMode ? 20 : 16), SizedBox(width: widget.isElderMode ? 10 : 8), Expanded(child: Text(content, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13)))]),
    );
  }

  RiskLevel _stringToRiskLevel(String riskString) {
    switch (riskString) {
      case '极高风险':
        return RiskLevel.critical;
      case '高风险':
        return RiskLevel.high;
      case '中风险':
        return RiskLevel.medium;
      default:
        return RiskLevel.low;
    }
  }

  String _getRiskLevelDescription(RiskLevel level) {
    switch (level) {
      case RiskLevel.high: return '需要密切关注';
      case RiskLevel.medium: return '需要注意观察';
      case RiskLevel.low: return '风险较低';
      case RiskLevel.critical: return '极高风险';
    }
  }
}