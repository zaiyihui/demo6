import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../config/theme.dart';
import '../../providers/mode_provider.dart';

class SymptomStatsScreen extends StatefulWidget {
  const SymptomStatsScreen({super.key});

  @override
  State<SymptomStatsScreen> createState() => _SymptomStatsScreenState();
}

class _SymptomStatsScreenState extends State<SymptomStatsScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get('/api/v1/symptoms/stats');
      if (response.data != null && response.data['data'] != null) {
        setState(() => _stats = response.data['data']);
      }
    } catch (e) {
      debugPrint('加载统计数据失败: $e');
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
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(List<dynamic> trendData, bool isElderMode) {
    if (trendData.isEmpty) {
      return Center(
        child: Text(
          '暂无趋势数据',
          style: TextStyle(fontSize: isElderMode ? 18 : 16, color: Colors.grey),
        ),
      );
    }

    int maxCount = 1;
    for (var item in trendData) {
      if (item['count'] > maxCount) {
        maxCount = item['count'];
      }
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '近7天症状趋势',
              style: TextStyle(fontSize: isElderMode ? 20 : 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: trendData.asMap().entries.map((entry) {
                final item = entry.value;
                final heightPercent = maxCount > 0 ? ((item['count'] as num) / maxCount) * 100 : 0.0;
                final height = heightPercent > 0 ? heightPercent : 5.0;

                Color barColor;
                switch (item['level']) {
                  case 3:
                    barColor = AppColors.dangerRed;
                    break;
                  case 2:
                    barColor = AppColors.warningOrange;
                    break;
                  default:
                    barColor = AppColors.primaryGreen;
                }

                return Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: isElderMode ? 120 : 80,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: isElderMode ? 36 : 24,
                            height: (isElderMode ? 120 : 80) * (height / 100),
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(4),
                                topRight: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: isElderMode ? 8 : 4),
                      Text(
                        item['date'].toString().split('-').last,
                        style: TextStyle(fontSize: isElderMode ? 12 : 10),
                      ),
                      if (item['count'] > 0)
                        Text(
                          item['count'].toString(),
                          style: TextStyle(fontSize: isElderMode ? 12 : 10, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: isElderMode ? 8 : 6),
            Row(
              children: [
                _buildLegend('轻微', AppColors.primaryGreen, isElderMode),
                SizedBox(width: isElderMode ? 16 : 12),
                _buildLegend('中等', AppColors.warningOrange, isElderMode),
                SizedBox(width: isElderMode ? 16 : 12),
                _buildLegend('严重', AppColors.dangerRed, isElderMode),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color, bool isElderMode) {
    return Row(
      children: [
        Container(
          width: isElderMode ? 16 : 12,
          height: isElderMode ? 16 : 12,
          color: color,
        ),
        SizedBox(width: isElderMode ? 6 : 4),
        Text(label, style: TextStyle(fontSize: isElderMode ? 14 : 12)),
      ],
    );
  }

  Widget _buildStatsList(String title, Map<String, dynamic> data, bool isElderMode) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedItems = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: isElderMode ? 20 : 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            ...sortedItems.take(5).map((entry) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _getSeverityLabel(entry.key) ?? entry.key,
                        style: TextStyle(fontSize: isElderMode ? 18 : 14),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isElderMode ? 12 : 8,
                        vertical: isElderMode ? 4 : 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        entry.value.toString(),
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String? _getSeverityLabel(String severity) {
    switch (severity) {
      case 'mild':
        return '轻微';
      case 'moderate':
        return '中等';
      case 'severe':
        return '严重';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    return Scaffold(
      appBar: AppBar(
        title: Text('症状统计', style: TextStyle(fontSize: isElderMode ? 24 : 20)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(isElderMode ? 20 : 16),
              child: Column(
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: isElderMode ? 16 : 12,
                    mainAxisSpacing: isElderMode ? 16 : 12,
                    children: [
                      _buildStatsCard(
                        '总记录数',
                        _stats['total_count'] ?? 0,
                        AppColors.accentBlue,
                        isElderMode,
                      ),
                      _buildStatsCard(
                        '近7天',
                        _stats['recent_7_days'] ?? 0,
                        AppColors.primaryGreen,
                        isElderMode,
                      ),
                      _buildStatsCard(
                        '近30天',
                        _stats['recent_30_days'] ?? 0,
                        AppColors.warningOrange,
                        isElderMode,
                      ),
                      _buildStatsCard(
                        '症状种类',
                        (_stats['symptom_counts'] as Map?)?.length ?? 0,
                        AppColors.medicationPink,
                        isElderMode,
                      ),
                    ],
                  ),
                  SizedBox(height: isElderMode ? 20 : 16),
                  _buildTrendChart(_stats['trend_data'] ?? [], isElderMode),
                  SizedBox(height: isElderMode ? 20 : 16),
                  _buildStatsList('症状分布', _stats['symptom_counts'] ?? {}, isElderMode),
                  SizedBox(height: isElderMode ? 20 : 16),
                  _buildStatsList('严重程度', _stats['severity_stats'] ?? {}, isElderMode),
                  SizedBox(height: isElderMode ? 20 : 16),
                  _buildStatsList('身体部位', _stats['body_part_stats'] ?? {}, isElderMode),
                ],
              ),
            ),
    );
  }
}