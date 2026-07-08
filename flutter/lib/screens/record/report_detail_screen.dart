import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/medical_report.dart';
import '../../providers/mode_provider.dart';
import '../../providers/report_provider.dart';

class ReportDetailScreen extends StatelessWidget {
  final MedicalReport report;

  const ReportDetailScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          report.fileName,
          style: TextStyle(fontSize: isElderMode ? 20 : 18),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (report.status == ReportStatus.completed)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _showShareOptions(context),
            ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMoreOptions(context),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        children: [
          _buildReportHeader(context, isElderMode),
          SizedBox(height: isElderMode ? 24 : 16),
          if (report.status == ReportStatus.completed && report.analysis != null)
            ..._buildAnalysisSection(context, report.analysis!, isElderMode),
          if (report.status != ReportStatus.completed) _buildProcessingStatus(context, isElderMode),
        ],
      ),
    );
  }

  Widget _buildReportHeader(BuildContext context, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isElderMode ? 16 : 12),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                  ),
                  child: Text(
                    report.type.icon,
                    style: TextStyle(fontSize: isElderMode ? 40 : 32),
                  ),
                ),
                SizedBox(width: isElderMode ? 16 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.type.label,
                        style: TextStyle(
                          fontSize: isElderMode ? 18 : 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report.fileName,
                        style: TextStyle(
                          fontSize: isElderMode ? 20 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isElderMode ? 12 : 8,
                    vertical: isElderMode ? 6 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: report.status.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    report.status.label,
                    style: TextStyle(
                      color: report.status.color,
                      fontWeight: FontWeight.bold,
                      fontSize: isElderMode ? 16 : 14,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(report.uploadedAt),
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnalysisSection(BuildContext context, ReportAnalysis analysis, bool isElderMode) {
    return [
      _buildHealthScore(analysis.healthScore, isElderMode),
      SizedBox(height: isElderMode ? 20 : 16),
      _buildSummary(analysis.summary, isElderMode),
      SizedBox(height: isElderMode ? 20 : 16),
      _buildFindings(analysis.findings, isElderMode),
      SizedBox(height: isElderMode ? 20 : 16),
      _buildRecommendations(context, analysis.recommendations, isElderMode),
    ];
  }

  Widget _buildHealthScore(String? score, bool isElderMode) {
    if (score == null) return const SizedBox();

    final intScore = int.tryParse(score) ?? 0;
    Color scoreColor;
    if (intScore >= 90) {
      scoreColor = Colors.green;
    } else if (intScore >= 70) {
      scoreColor = Colors.orange;
    } else {
      scoreColor = Colors.red;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          children: [
            Text(
              '健康评分',
              style: TextStyle(
                fontSize: isElderMode ? 20 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isElderMode ? 20 : 16),
            Container(
              width: isElderMode ? 140 : 120,
              height: isElderMode ? 140 : 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scoreColor, width: isElderMode ? 6 : 4),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      score,
                      style: TextStyle(
                        fontSize: isElderMode ? 48 : 36,
                        fontWeight: FontWeight.bold,
                        color: scoreColor,
                      ),
                    ),
                    Text(
                      '分',
                      style: TextStyle(fontSize: isElderMode ? 20 : 16),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Text(
              _getScoreComment(intScore),
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                color: scoreColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(String summary, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, size: isElderMode ? 28 : 24, color: Colors.blue),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '报告摘要',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Text(
              summary,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFindings(List<MedicalFinding> findings, bool isElderMode) {
    final groupedFindings = <String, List<MedicalFinding>>{};
    for (final finding in findings) {
      groupedFindings.putIfAbsent(finding.category, () => []).add(finding);
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, size: isElderMode ? 28 : 24, color: Colors.green),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '检查指标',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            ...groupedFindings.entries.map((entry) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: isElderMode ? 8 : 4),
                    ...entry.value.map((finding) => _buildFindingRow(finding, isElderMode)),
                    SizedBox(height: isElderMode ? 12 : 8),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildFindingRow(MedicalFinding finding, bool isElderMode) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 6 : 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              finding.name,
              style: TextStyle(fontSize: isElderMode ? 16 : 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${finding.value}${finding.unit ?? ''}',
                  style: TextStyle(
                    fontSize: isElderMode ? 16 : 14,
                    fontWeight: FontWeight.bold,
                    color: finding.status.color,
                  ),
                ),
                SizedBox(width: isElderMode ? 8 : 4),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isElderMode ? 8 : 6,
                    vertical: isElderMode ? 4 : 2,
                  ),
                  decoration: BoxDecoration(
                    color: finding.status.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    finding.status.label,
                    style: TextStyle(
                      fontSize: isElderMode ? 14 : 12,
                      color: finding.status.color,
                      fontWeight: FontWeight.bold,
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

  Widget _buildRecommendations(BuildContext context, List<String> recommendations, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, size: isElderMode ? 28 : 24, color: Colors.amber),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '健康建议',
                  style: TextStyle(
                    fontSize: isElderMode ? 20 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 16 : 12),
            Column(
              children: recommendations
                  .asMap()
                  .entries
                  .map((entry) => _buildRecommendationItem(
                        context,
                        index: entry.key + 1,
                        text: entry.value,
                        isElderMode: isElderMode,
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(
    BuildContext context, {
    required int index,
    required String text,
    required bool isElderMode,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 10 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isElderMode ? 32 : 24,
            height: isElderMode ? 32 : 24,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isElderMode ? 16 : 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: isElderMode ? 16 : 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingStatus(BuildContext context, bool isElderMode) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 32 : 24),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(
                strokeWidth: isElderMode ? 6 : 4,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: isElderMode ? 20 : 16),
              Text(
                report.status.label,
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isElderMode ? 8 : 4),
              Text(
                report.status == ReportStatus.uploading ? '正在上传文件...' : '正在智能分析报告内容...',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}年${date.month}月${date.day}日 ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getScoreComment(int score) {
    if (score >= 90) {
      return '健康状况优秀，继续保持！';
    } else if (score >= 80) {
      return '健康状况良好，注意保持！';
    } else if (score >= 70) {
      return '健康状况一般，需要关注！';
    } else {
      return '健康状况较差，建议咨询医生！';
    }
  }

  void _showShareOptions(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('分享功能开发中')),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('下载报告'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('下载功能开发中')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('删除报告'),
              textColor: Colors.red,
              onTap: () => _confirmDelete(context),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('取消'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这份报告吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              final reportProvider = context.read<ReportProvider>();
              final reportId = report.id;
              await reportProvider.deleteReport(reportId);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('删除成功')),
                );
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
