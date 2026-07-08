import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../widgets/risk_warning.dart';
import '../../utils/responsive_utils.dart';

/// 一键求助页面
class EmergencyHelpScreen extends StatefulWidget {
  const EmergencyHelpScreen({super.key});

  @override
  State<EmergencyHelpScreen> createState() => _EmergencyHelpScreenState();
}

class _EmergencyHelpScreenState extends State<EmergencyHelpScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  String _generatedText = '';
  String _selectedType = 'doctor';

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _generateDescription() {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入您的身体不适描述')),
      );
      return;
    }

    String generatedText = '';
    if (_selectedType == 'doctor') {
      generatedText = '''【患者病情说明】

尊敬的医生：

您好！我是您的患者，目前出现以下不适症状：

主要症状：
$description

为了方便您了解我的情况，请参考以下信息：

1. 症状持续时间：${_getTimeDescription()}
2. 症状严重程度：${_getSeverityDescription()}
3. 是否影响日常生活：${_getDailyImpactDescription()}

恳请医生根据我的描述给予专业指导和建议。

如需面诊，请告知合适的就诊时间。

谢谢！''';
    } else {
      generatedText = '''【家属沟通话术】

您好，护士站吗？

我是XX床患者的家属，我家病人今天感觉：

$description

具体情况如下：
- 症状已经持续${_getTimeDescription()}
- 病人描述${_getSeverityDescription()}
- ${_getDailyImpactDescription()}

请问这种情况需要怎么处理？
是否需要叫医生来看看？
有什么我们可以先做的护理措施吗？

谢谢！''';
    }

    setState(() => _generatedText = generatedText);
  }

  String _getTimeDescription() {
    return '请根据实际情况补充时间信息';
  }

  String _getSeverityDescription() {
    return '请根据实际情况补充严重程度';
  }

  String _getDailyImpactDescription() {
    return '请根据实际情况补充影响情况';
  }

  void _copyToClipboard() {
    if (_generatedText.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _generatedText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已复制到剪贴板，可直接发送给医生或家属')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('一键求助'),
        centerTitle: true,
        backgroundColor: Colors.red[50],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.red[50]!,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 说明卡片
              LiquidGlassCard(
                isElderMode: isElderMode,
                borderColor: Colors.red.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.red, size: isElderMode ? 28 : 24),
                        SizedBox(width: isElderMode ? 12 : 8),
                        Text(
                          '使用说明',
                          style: TextStyle(
                            fontSize: isElderMode ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[800],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isElderMode ? 12 : 8),
                    Text(
                      '当您感觉身体不适时，可以在此描述您的症状，系统将自动生成条理清晰、表述完整的病情说明，方便您发送给医生或家属。',
                      style: TextStyle(
                        fontSize: isElderMode ? 18 : 14,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),

              // 选择用途
              Text(
                '生成用途',
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              Row(
                children: [
                  Expanded(
                    child: _TypeOptionCard(
                      icon: Icons.medical_services,
                      title: '发给医生',
                      subtitle: '专业病情描述',
                      isSelected: _selectedType == 'doctor',
                      onTap: () => setState(() => _selectedType = 'doctor'),
                      isElderMode: isElderMode,
                    ),
                  ),
                  SizedBox(width: isElderMode ? 16 : 12),
                  Expanded(
                    child: _TypeOptionCard(
                      icon: Icons.family_restroom,
                      title: '通知家属',
                      subtitle: '沟通话术',
                      isSelected: _selectedType == 'family',
                      onTap: () => setState(() => _selectedType = 'family'),
                      isElderMode: isElderMode,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isElderMode ? 24 : 16),

              // 症状描述输入
              Text(
                '描述您的不适症状',
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              LiquidGlassCard(
                isElderMode: isElderMode,
                child: TextField(
                  controller: _descriptionController,
                  maxLines: 5,
                  style: TextStyle(fontSize: isElderMode ? 18 : 16),
                  decoration: InputDecoration(
                    hintText: '请详细描述您的不适症状，例如：\n• 具体哪里不舒服\n• 不舒服的感觉是什么样的\n• 这种情况持续多久了\n• 有没有其他伴随症状',
                    hintStyle: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),

              // 生成按钮
              ElevatedButton.icon(
                onPressed: _generateDescription,
                icon: Icon(Icons.auto_awesome, size: isElderMode ? 24 : 20),
                label: Text(
                  '生成专业描述',
                  style: TextStyle(fontSize: isElderMode ? 20 : 18),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
              SizedBox(height: isElderMode ? 24 : 16),

              // 生成结果
              if (_generatedText.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: isElderMode ? 28 : 24),
                    SizedBox(width: isElderMode ? 12 : 8),
                    Text(
                      '生成结果',
                      style: TextStyle(
                        fontSize: isElderMode ? 20 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isElderMode ? 12 : 8),
                LiquidGlassCard(
                  isElderMode: isElderMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _generatedText,
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 14,
                          height: 1.6,
                        ),
                      ),
                      SizedBox(height: isElderMode ? 20 : 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _copyToClipboard,
                              icon: Icon(Icons.copy, size: isElderMode ? 24 : 20),
                              label: Text('复制文本', style: TextStyle(fontSize: isElderMode ? 18 : 14)),
                              style: OutlinedButton.styleFrom(
                                minimumSize: Size(0, isElderMode ? 56 : 48),
                              ),
                            ),
                          ),
                          SizedBox(width: isElderMode ? 16 : 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('可将上述文本直接发送给医生或家属')),
                                );
                              },
                              icon: Icon(Icons.share, size: isElderMode ? 24 : 20),
                              label: Text('分享', style: TextStyle(fontSize: isElderMode ? 18 : 14)),
                              style: ElevatedButton.styleFrom(
                                minimumSize: Size(0, isElderMode ? 56 : 48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              EmergencyWarning(isElderMode: isElderMode),
              SizedBox(height: ResponsiveUtils.getSpacing(context)),
              MedicalDisclaimer(isElderMode: isElderMode),
              SizedBox(height: isElderMode ? 32 : 24),
              LiquidGlassCard(
                isElderMode: isElderMode,
                borderColor: Colors.orange.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.orange, size: ResponsiveUtils.getIconSize(context)),
                        SizedBox(width: ResponsiveUtils.getSpacing(context)),
                        Text(
                          '使用须知',
                          style: TextStyle(
                            fontSize: ResponsiveUtils.getTitleSize(context),
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: ResponsiveUtils.getSpacing(context)),
                    Text(
                      '• 本功能生成的描述仅供沟通参考，不能替代专业医疗诊断\n• 如症状严重或持续加重，请立即拨打120或前往医院急诊\n• 生成的文本应及时发送给医生或家属，以便获得专业指导\n• 请尽量详细描述症状，以便医生做出准确判断',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getBodySize(context),
                        color: Colors.grey[700],
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isElderMode;

  const _TypeOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: isElderMode ? 48 : 36,
              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey[600],
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(
              title,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.black87,
              ),
            ),
            SizedBox(height: isElderMode ? 4 : 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: isElderMode ? 14 : 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
