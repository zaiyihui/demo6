import 'package:flutter/material.dart';
import '../../config/theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isElderMode = MediaQuery.of(context).size.width < 600;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text('历史记录', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
          backgroundColor: isElderMode ? AppColors.backgroundLight : Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            tabs: const [
              Tab(text: '用药'),
              Tab(text: '症状'),
              Tab(text: '任务'),
              Tab(text: '报告'),
            ],
            labelStyle: TextStyle(fontSize: isElderMode ? 14 : 12),
          ),
        ),
        body: TabBarView(
          children: [
            _buildMedicationHistory(isElderMode),
            _buildSymptomHistory(isElderMode),
            _buildTaskHistory(isElderMode),
            _buildReportHistory(isElderMode),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationHistory(bool isElderMode) {
    return ListView(
      padding: EdgeInsets.all(isElderMode ? 16 : 20),
      children: const [
        _HistoryItem(
          title: '阿莫西林胶囊',
          subtitle: '2026-07-04 08:00',
          status: '已服用',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '布洛芬缓释胶囊',
          subtitle: '2026-07-04 12:00',
          status: '已服用',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '维生素C片',
          subtitle: '2026-07-04 18:00',
          status: '未服用',
          statusColor: Colors.orange,
        ),
        _HistoryItem(
          title: '阿莫西林胶囊',
          subtitle: '2026-07-03 08:00',
          status: '已服用',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '布洛芬缓释胶囊',
          subtitle: '2026-07-03 12:00',
          status: '已服用',
          statusColor: Colors.green,
        ),
      ],
    );
  }

  Widget _buildSymptomHistory(bool isElderMode) {
    return ListView(
      padding: EdgeInsets.all(isElderMode ? 16 : 20),
      children: const [
        _HistoryItem(
          title: '头痛',
          subtitle: '2026-07-04 10:30',
          status: '轻微',
          statusColor: Colors.blue,
        ),
        _HistoryItem(
          title: '乏力',
          subtitle: '2026-07-04 14:00',
          status: '中等',
          statusColor: Colors.orange,
        ),
        _HistoryItem(
          title: '伤口疼痛',
          subtitle: '2026-07-03 09:15',
          status: '轻微',
          statusColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildTaskHistory(bool isElderMode) {
    return ListView(
      padding: EdgeInsets.all(isElderMode ? 16 : 20),
      children: const [
        _HistoryItem(
          title: '康复训练',
          subtitle: '2026-07-04 09:00',
          status: '已完成',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '散步30分钟',
          subtitle: '2026-07-04 16:00',
          status: '已完成',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '康复训练',
          subtitle: '2026-07-03 09:00',
          status: '已完成',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '复查预约',
          subtitle: '2026-07-03 14:00',
          status: '进行中',
          statusColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildReportHistory(bool isElderMode) {
    return ListView(
      padding: EdgeInsets.all(isElderMode ? 16 : 20),
      children: const [
        _HistoryItem(
          title: '血常规报告',
          subtitle: '2026-07-02',
          status: '已查看',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: 'CT检查报告',
          subtitle: '2026-06-28',
          status: '已查看',
          statusColor: Colors.green,
        ),
        _HistoryItem(
          title: '术后复查报告',
          subtitle: '2026-06-20',
          status: '已查看',
          statusColor: Colors.green,
        ),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final Color statusColor;

  const _HistoryItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final isElderMode = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: isElderMode ? 18 : 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[500])),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: isElderMode ? 12 : 10, vertical: isElderMode ? 6 : 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: isElderMode ? 14 : 12,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}