import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../config/theme.dart';
import '../../providers/mode_provider.dart';

class MedicationInteractionScreen extends StatefulWidget {
  const MedicationInteractionScreen({super.key});

  @override
  State<MedicationInteractionScreen> createState() => _MedicationInteractionScreenState();
}

class _MedicationInteractionScreenState extends State<MedicationInteractionScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic> _result = {};

  @override
  void initState() {
    super.initState();
    _checkInteractions();
  }

  Future<void> _checkInteractions() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/api/v1/medications/interactions');
      if (response.data != null && response.data['data'] != null) {
        setState(() => _result = response.data['data']);
      }
    } catch (e) {
      debugPrint('检查药物相互作用失败: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildStatsCard(String title, int value, Color color, bool isElderMode) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          children: [
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: isElderMode ? 42 : 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: isElderMode ? 8 : 6),
            Text(
              title,
              style: TextStyle(fontSize: isElderMode ? 18 : 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractionCard(dynamic interaction, bool isElderMode) {
    final level = interaction['level'];
    Color borderColor;
    Color bgColor;
    IconData icon;

    switch (level) {
      case 'danger':
        borderColor = AppColors.dangerRed;
        bgColor = AppColors.dangerRed.withValues(alpha: 0.08);
        icon = Icons.error;
        break;
      case 'warning':
        borderColor = AppColors.warningOrange;
        bgColor = AppColors.warningOrange.withValues(alpha: 0.08);
        icon = Icons.warning;
        break;
      default:
        borderColor = AppColors.accentBlue;
        bgColor = AppColors.accentBlue.withValues(alpha: 0.08);
        icon = Icons.info;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 2),
      ),
      color: bgColor,
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: isElderMode ? 32 : 24,
                  color: borderColor,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  interaction['levelName'] ?? '未知',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                    color: borderColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isElderMode ? 12 : 8,
                vertical: isElderMode ? 8 : 4,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Text(
                    interaction['drugA'],
                    style: TextStyle(fontSize: isElderMode ? 18 : 14, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(width: isElderMode ? 12 : 8),
                  Icon(Icons.arrow_right, size: isElderMode ? 24 : 18, color: borderColor),
                  SizedBox(width: isElderMode ? 12 : 8),
                  Text(
                    interaction['drugB'],
                    style: TextStyle(fontSize: isElderMode ? 18 : 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(
              '相互作用描述:',
              style: TextStyle(fontSize: isElderMode ? 16 : 13, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: isElderMode ? 4 : 2),
            Text(
              interaction['description'],
              style: TextStyle(fontSize: isElderMode ? 16 : 13),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Container(
              padding: EdgeInsets.all(isElderMode ? 12 : 8),
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '建议:',
                    style: TextStyle(fontSize: isElderMode ? 16 : 13, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: isElderMode ? 4 : 2),
                  Text(
                    interaction['recommendation'],
                    style: TextStyle(fontSize: isElderMode ? 16 : 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final interactions = _result['interactions'] ?? [];
    final dangerCount = _result['dangerCount'] ?? 0;
    final warningCount = _result['warningCount'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('药物相互作用检查', style: TextStyle(fontSize: isElderMode ? 24 : 20)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isElderMode ? 20 : 16),
              child: Column(
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: isElderMode ? 12 : 8,
                    mainAxisSpacing: isElderMode ? 12 : 8,
                    children: [
                      _buildStatsCard(
                        '相互作用',
                        _result['totalCount'] ?? 0,
                        AppColors.accentBlue,
                        isElderMode,
                      ),
                      _buildStatsCard(
                        '危险',
                        dangerCount,
                        AppColors.dangerRed,
                        isElderMode,
                      ),
                      _buildStatsCard(
                        '警告',
                        warningCount,
                        AppColors.warningOrange,
                        isElderMode,
                      ),
                    ],
                  ),
                  SizedBox(height: isElderMode ? 20 : 16),
                  if (interactions.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: isElderMode ? 80 : 60,
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(height: isElderMode ? 16 : 12),
                          Text(
                            '您当前的用药组合安全',
                            style: TextStyle(fontSize: isElderMode ? 22 : 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: isElderMode ? 8 : 6),
                          Text(
                            '未检测到药物相互作用风险',
                            style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  if (interactions.isNotEmpty)
                    ...interactions.map((interaction) => Padding(
                          padding: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
                          child: _buildInteractionCard(interaction, isElderMode),
                        )).toList(),
                ],
              ),
            ),
    );
  }
}