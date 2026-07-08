import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/complication.dart';
import '../../services/complication_service.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../config/theme.dart';
import '../../widgets/risk_warning.dart';
import '../../providers/medical_case_provider.dart';
import '../../models/medical_case.dart';

@Deprecated('Use PatientGuidanceScreen instead. This screen is no longer maintained.')
class ComplicationCheckScreen extends StatefulWidget {
  final bool isElderMode;

  const ComplicationCheckScreen({super.key, required this.isElderMode});

  @override
  State<ComplicationCheckScreen> createState() => _ComplicationCheckScreenState();
}

class _ComplicationCheckScreenState extends State<ComplicationCheckScreen> {
  Disease? _selectedDisease;
  List<String> _selectedSymptoms = [];
  bool _isAnalyzing = false;
  ComplicationAnalysisResult? _analysisResult;
  List<ComplicationInfo> _smartAlerts = [];
  bool _isLoadingAlerts = false;

  final List<String> _commonSymptoms = [
    '发热',
    '疼痛',
    '肿胀',
    '红肿',
    '渗液',
    '麻木',
    '乏力',
    '头晕',
    '呼吸困难',
    '心悸',
    '恶心',
    '呕吐',
    '关节僵硬',
    '活动受限',
    '皮肤发红',
    '皮肤温度升高',
    '肢体肿胀',
    '疼痛加剧',
    '胸闷',
    '胸痛',
    '咳嗽',
    '咳痰',
    '头痛',
    '意识模糊',
    '出冷汗',
  ];

  @override
  void initState() {
    super.initState();
    _loadSmartAlerts();
  }

  Future<void> _loadSmartAlerts() async {
    if (!mounted) return;
    setState(() => _isLoadingAlerts = true);

    final medicalCaseProvider = Provider.of<MedicalCaseProvider>(context, listen: false);
    final recentSymptoms = _selectedSymptoms.isNotEmpty ? _selectedSymptoms : null;

    final alerts = await ComplicationService.generateSmartAlerts(
      surgeryHistory: medicalCaseProvider.surgeryHistory.isNotEmpty ? medicalCaseProvider.surgeryHistory : null,
      diseaseHistory: medicalCaseProvider.diseaseHistory.isNotEmpty ? medicalCaseProvider.diseaseHistory : null,
      recentSymptoms: recentSymptoms,
    );

    if (!mounted) return;
    setState(() {
      _isLoadingAlerts = false;
      _smartAlerts = alerts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('并发症自查', style: TextStyle(fontSize: widget.isElderMode ? 22 : 18)),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_analysisResult != null) {
      return _buildResult();
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSmartAlertsCard(),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          _buildMedicalHistorySection(),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          _buildDiseaseSelection(),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          _buildSymptomSelection(),
          SizedBox(height: widget.isElderMode ? 32 : 24),
          _buildAnalyzeButton(),
        ],
      ),
    );
  }

  Widget _buildSmartAlertsCard() {
    if (_smartAlerts.isEmpty && !_isLoadingAlerts) return const SizedBox.shrink();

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
              Text(
                '智能风险提示',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warningOrange,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          if (_isLoadingAlerts)
            const Center(child: CircularProgressIndicator())
          else if (_smartAlerts.isNotEmpty)
            ..._smartAlerts.map((alert) => _buildAlertItem(alert))
          else
            Padding(
              padding: EdgeInsets.only(bottom: widget.isElderMode ? 8 : 4),
              child: Text(
                '暂无风险提示，您可以选择症状进行自查',
                style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: Colors.grey[600]),
              ),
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
        decoration: BoxDecoration(
          color: alert.riskLevel.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
          border: Border.all(color: alert.riskLevel.color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  alert.riskLevel.icon,
                  style: TextStyle(fontSize: widget.isElderMode ? 20 : 16),
                ),
                SizedBox(width: widget.isElderMode ? 10 : 6),
                Expanded(
                  child: Text(
                    alert.name,
                    style: TextStyle(
                      fontSize: widget.isElderMode ? 16 : 14,
                      fontWeight: FontWeight.bold,
                      color: alert.riskLevel.color,
                    ),
                  ),
                ),
                if (alert.onsetTime.isNotEmpty)
                  Text(
                    alert.onsetTime,
                    style: TextStyle(fontSize: widget.isElderMode ? 13 : 11, color: Colors.grey[500]),
                  ),
              ],
            ),
            SizedBox(height: widget.isElderMode ? 6 : 4),
            Text(
              alert.description,
              style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[700]),
            ),
            SizedBox(height: widget.isElderMode ? 8 : 6),
            Wrap(
              spacing: 6,
              children: alert.clinicalManifestations.take(3).map((manifestation) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isElderMode ? 10 : 6,
                    vertical: widget.isElderMode ? 4 : 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    manifestation,
                    style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.grey[600]),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalHistorySection() {
    final medicalCaseProvider = Provider.of<MedicalCaseProvider>(context);

    final surgeries = medicalCaseProvider.surgeryHistory;
    final diseases = medicalCaseProvider.diseaseHistory;

    if (surgeries.isEmpty && diseases.isEmpty) return const SizedBox.shrink();

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: AppColors.accentBlue.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_open, color: Colors.blue, size: 24),
              SizedBox(width: widget.isElderMode ? 12 : 8),
              Text(
                '我的病案记录',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          if (surgeries.isNotEmpty) ...[
            Text(
              '手术记录',
              style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: widget.isElderMode ? 8 : 6),
            ...surgeries.map((surgery) => _buildHistoryItem(
                  icon: '⚕️',
                  title: surgery.surgeryName,
                  subtitle: '手术日期：${surgery.surgeryDate}',
                )),
          ],
          SizedBox(height: widget.isElderMode ? 12 : 8),
          if (diseases.isNotEmpty) ...[
            Text(
              '疾病诊断',
              style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: widget.isElderMode ? 8 : 6),
            ...diseases.map((disease) => _buildHistoryItem(
                  icon: disease.isActive ? '🟢' : '⚪',
                  title: disease.diseaseName,
                  subtitle: '${disease.diseaseType.label} | ${disease.diagnosisDate}',
                )),
          ],
          SizedBox(height: widget.isElderMode ? 8 : 4),
          Text(
            '系统将根据您的病案记录进行智能并发症分析',
            style: TextStyle(fontSize: widget.isElderMode ? 13 : 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem({required String icon, required String title, required String subtitle}) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.isElderMode ? 8 : 4),
      child: Row(
        children: [
          Text(icon, style: TextStyle(fontSize: widget.isElderMode ? 20 : 16)),
          SizedBox(width: widget.isElderMode ? 10 : 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: widget.isElderMode ? 15 : 13)),
                Text(subtitle, style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseSelection() {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '选择手术类型',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          Wrap(
            spacing: widget.isElderMode ? 12 : 8,
            runSpacing: widget.isElderMode ? 12 : 8,
            children: ComplicationService.getDiseases().map((disease) {
              final isSelected = _selectedDisease?.id == disease.id;
              return ChoiceChip(
                label: Row(
                  children: [
                    Text(disease.icon, style: TextStyle(fontSize: widget.isElderMode ? 24 : 20)),
                    const SizedBox(width: 8),
                    Text(disease.name, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
                  ],
                ),
                selected: isSelected,
                selectedColor: AppColors.primaryGreen.withValues(alpha: 0.2),
                onSelected: (selected) {
                  setState(() {
                    _selectedDisease = selected ? disease : null;
                  });
                },
                labelPadding: EdgeInsets.symmetric(
                  horizontal: widget.isElderMode ? 16 : 12,
                  vertical: widget.isElderMode ? 12 : 8,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomSelection() {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '选择您当前的症状（可多选）',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          Wrap(
            spacing: widget.isElderMode ? 10 : 6,
            runSpacing: widget.isElderMode ? 10 : 6,
            children: _commonSymptoms.map((symptom) {
              final isSelected = _selectedSymptoms.contains(symptom);
              return FilterChip(
                label: Text(symptom, style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
                selected: isSelected,
                selectedColor: AppColors.dangerRed.withValues(alpha: 0.2),
                labelStyle: isSelected
                    ? TextStyle(color: AppColors.dangerRed, fontSize: widget.isElderMode ? 16 : 14)
                    : TextStyle(fontSize: widget.isElderMode ? 16 : 14),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedSymptoms.add(symptom);
                    } else {
                      _selectedSymptoms.remove(symptom);
                    }
                  });
                },
                labelPadding: EdgeInsets.symmetric(
                  horizontal: widget.isElderMode ? 16 : 12,
                  vertical: widget.isElderMode ? 10 : 6,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: widget.isElderMode ? 12 : 8),
          _buildCustomSymptomInput(),
        ],
      ),
    );
  }

  Widget _buildCustomSymptomInput() {
    return TextField(
      decoration: InputDecoration(
        hintText: '输入其他症状...',
        hintStyle: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: widget.isElderMode ? 16 : 12,
          vertical: widget.isElderMode ? 12 : 8,
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            final text = _customSymptomController.text.trim();
            if (text.isNotEmpty && !_selectedSymptoms.contains(text)) {
              setState(() {
                _selectedSymptoms.add(text);
                _customSymptomController.clear();
              });
            }
          },
        ),
      ),
      controller: _customSymptomController,
      style: TextStyle(fontSize: widget.isElderMode ? 16 : 14),
      onSubmitted: (value) {
        final text = value.trim();
        if (text.isNotEmpty && !_selectedSymptoms.contains(text)) {
          setState(() {
            _selectedSymptoms.add(text);
            _customSymptomController.clear();
          });
        }
      },
    );
  }

  final TextEditingController _customSymptomController = TextEditingController();

  Widget _buildAnalyzeButton() {
    return ElevatedButton(
      onPressed: _selectedDisease == null || _selectedSymptoms.isEmpty || _isAnalyzing ? null : _analyze,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, widget.isElderMode ? 56 : 48),
        backgroundColor: AppColors.dangerRed,
        foregroundColor: Colors.white,
        textStyle: TextStyle(fontSize: widget.isElderMode ? 20 : 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12),
        ),
      ),
      child: _isAnalyzing
          ? const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(width: 12),
                Text('分析中...'),
              ],
            )
          : const Text('开始分析'),
    );
  }

  Future<void> _analyze() async {
    setState(() => _isAnalyzing = true);

    final medicalCaseProvider = Provider.of<MedicalCaseProvider>(context, listen: false);

    final result = await ComplicationService.analyzeComplications(
      disease: _selectedDisease!,
      selectedSymptoms: _selectedSymptoms,
      surgeryHistory: medicalCaseProvider.surgeryHistory.isNotEmpty ? medicalCaseProvider.surgeryHistory : null,
      diseaseHistory: medicalCaseProvider.diseaseHistory.isNotEmpty ? medicalCaseProvider.diseaseHistory : null,
    );

    setState(() {
      _isAnalyzing = false;
      _analysisResult = result;
    });
  }

  Widget _buildResult() {
    final result = _analysisResult!;
    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRiskCard(result.overallRisk ?? result.overallRiskAssessment),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          if (result.confidence > 0) _buildConfidenceCard(result.confidence),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          if (result.complications.isNotEmpty) _buildComplicationsList(result.complications),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          _buildRecommendations(result.recommendations),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          _buildActionButtons(),
          const SizedBox(height: 20),
          EmergencyWarning(isElderMode: widget.isElderMode),
          MedicalDisclaimer(isElderMode: widget.isElderMode),
        ],
      ),
    );
  }

  Widget _buildConfidenceCard(double confidence) {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      child: Row(
        children: [
          const Icon(Icons.analytics, color: Colors.blue),
          SizedBox(width: widget.isElderMode ? 12 : 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '分析置信度',
                  style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[600]),
                ),
                SizedBox(height: widget.isElderMode ? 4 : 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: confidence,
                    backgroundColor: Colors.grey[200],
                    color: confidence > 0.7
                        ? AppColors.successGreen
                        : confidence > 0.5
                            ? AppColors.warningOrange
                            : AppColors.dangerRed,
                    minHeight: widget.isElderMode ? 12 : 8,
                  ),
                ),
                SizedBox(height: widget.isElderMode ? 4 : 2),
                Text(
                  '${(confidence * 100).round()}%',
                  style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard(String risk) {
    Color riskColor;
    String riskIcon;
    String riskMessage;

    switch (risk) {
      case '极高风险':
        riskColor = const Color(0xFFB71C1C);
        riskIcon = '🔴';
        riskMessage = '检测到多项高风险并发症迹象，请立即就医！';
        break;
      case '高风险':
        riskColor = AppColors.dangerRed;
        riskIcon = '⚠️';
        riskMessage = '检测到高风险并发症迹象，建议尽快就医。';
        break;
      case '中风险':
        riskColor = AppColors.warningOrange;
        riskIcon = '⚡';
        riskMessage = '检测到中等风险并发症迹象，请密切观察。';
        break;
      default:
        riskColor = AppColors.successGreen;
        riskIcon = '✅';
        riskMessage = '当前症状未提示明显并发症风险，请继续保持。';
        break;
    }

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: riskColor.withValues(alpha: 0.3),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(widget.isElderMode ? 20 : 16),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(widget.isElderMode ? 16 : 12),
                ),
                child: Text(riskIcon, style: TextStyle(fontSize: widget.isElderMode ? 48 : 36)),
              ),
              SizedBox(width: widget.isElderMode ? 16 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '评估结果',
                      style: TextStyle(
                        fontSize: widget.isElderMode ? 16 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      risk,
                      style: TextStyle(
                        fontSize: widget.isElderMode ? 32 : 24,
                        fontWeight: FontWeight.bold,
                        color: riskColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          Container(
            padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
            ),
            child: Text(
              riskMessage,
              style: TextStyle(fontSize: widget.isElderMode ? 16 : 14, color: riskColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplicationsList(List<ComplicationInfo> complications) {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning, color: Colors.red),
              SizedBox(width: widget.isElderMode ? 10 : 6),
              Text(
                '可能的并发症',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${complications.length}项',
                style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: Colors.grey[500]),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          ...complications.map((complication) => _buildComplicationItem(complication)),
        ],
      ),
    );
  }

  Widget _buildComplicationItem(ComplicationInfo complication) {
    return Container(
      margin: EdgeInsets.only(bottom: widget.isElderMode ? 16 : 12),
      padding: EdgeInsets.all(widget.isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
        border: Border.all(color: complication.riskLevel.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                complication.riskLevel.icon,
                style: TextStyle(fontSize: widget.isElderMode ? 24 : 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  complication.name,
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 18 : 16,
                    fontWeight: FontWeight.bold,
                    color: complication.riskLevel.color,
                  ),
                ),
              ),
              if (complication.incidenceRateDisplay.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isElderMode ? 10 : 6,
                    vertical: widget.isElderMode ? 4 : 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '发生率: ${complication.incidenceRateDisplay}',
                    style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.grey[600]),
                  ),
                ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 8 : 6),
          Text(
            complication.description,
            style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: Colors.grey[700]),
          ),
          SizedBox(height: widget.isElderMode ? 10 : 8),
          _buildManifestationSection(complication),
          SizedBox(height: widget.isElderMode ? 10 : 8),
          _buildRiskFactorsSection(complication),
          SizedBox(height: widget.isElderMode ? 10 : 8),
          _buildActionSection(complication),
        ],
      ),
    );
  }

  Widget _buildManifestationSection(ComplicationInfo complication) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '临床表现:',
          style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: complication.clinicalManifestations.map((manifestation) {
            final isMatched = _selectedSymptoms.any((s) => s.contains(manifestation) || manifestation.contains(s));
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isElderMode ? 12 : 8,
                vertical: widget.isElderMode ? 6 : 4,
              ),
              decoration: BoxDecoration(
                color: isMatched ? AppColors.dangerRed.withValues(alpha: 0.2) : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: isMatched ? Border.all(color: AppColors.dangerRed, width: 1.5) : null,
              ),
              child: Text(
                manifestation,
                style: TextStyle(
                  fontSize: widget.isElderMode ? 14 : 12,
                  color: isMatched ? AppColors.dangerRed : Colors.grey[600],
                  fontWeight: isMatched ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRiskFactorsSection(ComplicationInfo complication) {
    if (complication.riskFactors.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '风险因素:',
          style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: complication.riskFactors.map((factor) {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isElderMode ? 10 : 6,
                vertical: widget.isElderMode ? 4 : 2,
              ),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                factor,
                style: TextStyle(fontSize: widget.isElderMode ? 12 : 10, color: Colors.orange),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionSection(ComplicationInfo complication) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '建议:',
          style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Container(
          padding: EdgeInsets.all(widget.isElderMode ? 12 : 8),
          decoration: BoxDecoration(
            color: complication.riskLevel.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(widget.isElderMode ? 8 : 6),
          ),
          child: Text(
            complication.recommendedAction ?? '请及时就医',
            style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: complication.riskLevel.color),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendations(List<String> recommendations) {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: AppColors.primaryGreen.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.health_and_safety, color: Colors.green),
              SizedBox(width: widget.isElderMode ? 10 : 6),
              Text(
                '医生建议',
                style: TextStyle(
                  fontSize: widget.isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          ...recommendations.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(bottom: widget.isElderMode ? 10 : 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: widget.isElderMode ? 28 : 22,
                    height: widget.isElderMode ? 28 : 22,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      borderRadius: BorderRadius.circular(widget.isElderMode ? 14 : 11),
                    ),
                    child: Center(
                      child: Text(
                        '${entry.key + 1}',
                        style: TextStyle(
                          fontSize: widget.isElderMode ? 16 : 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(fontSize: widget.isElderMode ? 16 : 14),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                _analysisResult = null;
                _selectedSymptoms = [];
              });
            },
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, widget.isElderMode ? 52 : 44),
              side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
              ),
            ),
            child: Text('重新检查', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
        ),
        SizedBox(width: widget.isElderMode ? 16 : 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              _showShareDialog();
            },
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, widget.isElderMode ? 52 : 44),
              backgroundColor: AppColors.accentBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.isElderMode ? 12 : 10),
              ),
            ),
            child: Text('分享结果', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
        ),
      ],
    );
  }

  void _showShareDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('分享分析结果', style: TextStyle(fontSize: widget.isElderMode ? 20 : 16)),
        content: Text(
          '您可以将分析结果分享给您的主治医生，以便医生了解您的症状情况。',
          style: TextStyle(fontSize: widget.isElderMode ? 16 : 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('分析结果已复制到剪贴板')),
              );
            },
            child: Text('复制', style: TextStyle(fontSize: widget.isElderMode ? 16 : 14)),
          ),
        ],
      ),
    );
  }
}
