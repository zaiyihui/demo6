import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/symptom_provider.dart';
import '../../models/symptom.dart';
import '../../widgets/risk_warning.dart';

/// 添加症状记录页面
class AddSymptomScreen extends StatefulWidget {
  const AddSymptomScreen({super.key});

  @override
  State<AddSymptomScreen> createState() => _AddSymptomScreenState();
}

class _AddSymptomScreenState extends State<AddSymptomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomController = TextEditingController();
  final _descriptionController = TextEditingController();
  SymptomSeverity _severity = SymptomSeverity.mild;
  String _selectedBodyPart = '头部';
  int _painLevel = 3;

  final List<String> _bodyParts = [
    '头部',
    '眼部',
    '耳部',
    '鼻部',
    '口腔',
    '颈部',
    '胸部',
    '腹部',
    '背部',
    '腰部',
    '手臂',
    '手部',
    '腿部',
    '足部',
    '其他',
  ];

  @override
  void dispose() {
    _symptomController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('记录症状'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(isElderMode ? 24 : 16),
          children: [
            // 症状名称
            _buildSectionTitle('症状名称', isElderMode),
            TextFormField(
              controller: _symptomController,
              decoration: InputDecoration(
                hintText: '如：头痛、发热、恶心...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入症状名称';
                }
                return null;
              },
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 部位选择
            _buildSectionTitle('不适部位', isElderMode),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _bodyParts.map((part) {
                final isSelected = _selectedBodyPart == part;
                return ChoiceChip(
                  label: Text(part),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedBodyPart = part);
                  },
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  labelStyle: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    color: isSelected ? Theme.of(context).colorScheme.primary : null,
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 疼痛等级
            _buildSectionTitle('不适程度', isElderMode),
            Row(
              children: [
                const Icon(Icons.sentiment_satisfied, color: Colors.green),
                Expanded(
                  child: Slider(
                    value: _painLevel.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: _painLevel.toString(),
                    onChanged: (value) {
                      setState(() => _painLevel = value.round());
                    },
                  ),
                ),
                const Icon(Icons.sentiment_very_dissatisfied, color: Colors.red),
              ],
            ),
            Center(
              child: Text(
                '等级: $_painLevel',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 严重程度
            _buildSectionTitle('严重程度', isElderMode),
            SegmentedButton<SymptomSeverity>(
              segments: const [
                ButtonSegment(value: SymptomSeverity.mild, label: Text('轻微')),
                ButtonSegment(value: SymptomSeverity.moderate, label: Text('中等')),
                ButtonSegment(value: SymptomSeverity.severe, label: Text('严重')),
                ButtonSegment(value: SymptomSeverity.critical, label: Text('危重')),
              ],
              selected: {_severity},
              onSelectionChanged: (Set<SymptomSeverity> selection) {
                setState(() => _severity = selection.first);
              },
            ),
            SizedBox(height: isElderMode ? 24 : 16),

            // 描述
            _buildSectionTitle('详细描述（可选）', isElderMode),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: '描述您的症状...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: TextStyle(fontSize: isElderMode ? 18 : 16),
            ),
            SizedBox(height: isElderMode ? 32 : 24),

            // 保存按钮
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
              ),
              child: Text('保存记录', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
            ),
            SizedBox(height: isElderMode ? 24 : 16),
            MedicalDisclaimer(isElderMode: isElderMode),
            RiskWarningCard(
              title: '症状记录提醒',
              description: '症状记录仅作为康复跟踪参考，不能替代专业医疗诊断。如果症状严重或持续不缓解，请及时就医。记录时请尽可能详细描述症状特征，以便医生更好地了解您的情况。',
              recommendation: '建议定期回顾症状变化趋势，与医生保持沟通。',
              isElderMode: isElderMode,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isElderMode) {
    return Padding(
      padding: EdgeInsets.only(bottom: isElderMode ? 12 : 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isElderMode ? 18 : 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final symptom = SymptomRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        userId: 0,
        symptom: _symptomController.text,
        description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
        severity: _severity,
        bodyPart: _selectedBodyPart,
        occurredAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      context.read<SymptomProvider>().addSymptom(symptom);
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('症状记录已保存')),
      );
    }
  }
}
