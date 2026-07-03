import 'package:flutter/material.dart';
import '../../models/complication.dart';
import '../../services/complication_service.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../config/theme.dart';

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

  final List<String> _commonSymptoms = [
    '发热', '疼痛', '肿胀', '红肿', '渗液', '麻木', '乏力', '头晕',
    '呼吸困难', '心悸', '恶心', '呕吐', '关节僵硬', '活动受限',
    '皮肤发红', '皮肤温度升高', '肢体肿胀', '疼痛加剧',
  ];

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
          _buildDiseaseSelection(),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          _buildSymptomSelection(),
          SizedBox(height: widget.isElderMode ? 32 : 24),
          _buildAnalyzeButton(),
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
        ],
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return ElevatedButton(
      onPressed: _selectedDisease == null || _selectedSymptoms.isEmpty || _isAnalyzing
          ? null
          : _analyze,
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
    final result = await ComplicationService.analyzeComplications(
      disease: _selectedDisease!,
      selectedSymptoms: _selectedSymptoms,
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
          if (result.complications.isNotEmpty) _buildComplicationsList(result.complications),
          SizedBox(height: widget.isElderMode ? 20 : 16),
          _buildRecommendations(result.recommendations),
          SizedBox(height: widget.isElderMode ? 24 : 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _analysisResult = null;
                _selectedSymptoms = [];
              });
            },
            child: Text('重新检查', style: TextStyle(fontSize: widget.isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard(String risk) {
    Color riskColor;
    String riskIcon;
    switch (risk) {
      case '高风险':
        riskColor = AppColors.dangerRed;
        riskIcon = '⚠️';
        break;
      case '中风险':
        riskColor = AppColors.warningOrange;
        riskIcon = '⚡';
        break;
      default:
        riskColor = AppColors.successGreen;
        riskIcon = '✅';
        break;
    }

    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: riskColor.withValues(alpha: 0.3),
      child: Row(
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
                const SizedBox(height: 4),
                Text(
                  '基于您选择的症状，系统评估您的并发症风险等级',
                  style: TextStyle(
                    fontSize: widget.isElderMode ? 14 : 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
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
          Text(
            '可能的并发症',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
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
              Text(
                complication.name,
                style: TextStyle(
                  fontSize: widget.isElderMode ? 18 : 16,
                  fontWeight: FontWeight.bold,
                  color: complication.riskLevel.color,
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
          Text(
            '临床表现:',
            style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: complication.clinicalManifestations.map((manifestation) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isElderMode ? 12 : 8,
                  vertical: widget.isElderMode ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dangerRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  manifestation,
                  style: TextStyle(fontSize: widget.isElderMode ? 14 : 12, color: AppColors.dangerRed),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: widget.isElderMode ? 10 : 8),
          Text(
            '建议:',
            style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            complication.recommendedAction ?? '请及时就医',
            style: TextStyle(fontSize: widget.isElderMode ? 15 : 13, color: AppColors.dangerRed),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(List<String> recommendations) {
    return LiquidGlassCard(
      isElderMode: widget.isElderMode,
      borderColor: AppColors.primaryGreen.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '医生建议',
            style: TextStyle(
              fontSize: widget.isElderMode ? 20 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: widget.isElderMode ? 16 : 12),
          ...recommendations.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(bottom: widget.isElderMode ? 10 : 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key + 1}.',
                    style: TextStyle(
                      fontSize: widget.isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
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
}