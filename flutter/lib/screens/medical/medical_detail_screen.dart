import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medical_provider.dart';
import '../../models/medical_record.dart';

/// 医嘱详情页面
class MedicalDetailScreen extends StatefulWidget {
  final int recordId;

  const MedicalDetailScreen({super.key, required this.recordId});

  @override
  State<MedicalDetailScreen> createState() => _MedicalDetailScreenState();
}

class _MedicalDetailScreenState extends State<MedicalDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    await context.read<MedicalProvider>().loadRecordDetail(widget.recordId);
  }

  @override
  Widget build(BuildContext context) {
    final medicalProvider = context.watch<MedicalProvider>();
    final record = medicalProvider.currentRecord;
    final isElderMode = context.watch<MedicalProvider>().isParsing;

    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('医嘱详情')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('医嘱详情'),
        actions: [
          if (record.status != 'completed')
            TextButton(
              onPressed: () async {
                await medicalProvider.parseMedical(widget.recordId);
              },
              child: const Text('重新解析'),
            ),
        ],
      ),
      body: medicalProvider.isParsing
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('AI正在解析医嘱，请稍候...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 解析状态
                  _buildStatusCard(record),
                  const SizedBox(height: 16),

                  // 解析结果
                  if (record.parsedResult != null) ...[
                    _buildResultCard(record.parsedResult!, isElderMode),
                    const SizedBox(height: 16),

                    // 饮食禁忌
                    if (record.parsedResult!.dietTaboos.isNotEmpty) _buildDietCard(record.parsedResult!, isElderMode),

                    // 运动限制
                    if (record.parsedResult!.exerciseLimit.isNotEmpty)
                      _buildExerciseCard(record.parsedResult!, isElderMode),

                    // 复查时间
                    if (record.parsedResult!.recheckTime.isNotEmpty) _buildRecheckCard(record.parsedResult!),
                  ],

                  // 原图/原文
                  if (record.fileUrl.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildOriginalCard(record),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard(MedicalRecord record) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (record.status) {
      case 'completed':
        statusColor = Colors.green;
        statusText = '解析完成';
        statusIcon = Icons.check_circle;
        break;
      case 'processing':
        statusColor = Colors.blue;
        statusText = '解析中';
        statusIcon = Icons.hourglass_empty;
        break;
      default:
        statusColor = Colors.orange;
        statusText = '待解析';
        statusIcon = Icons.pending;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  if (record.parsedAt != null)
                    Text(
                      '解析时间: ${_formatDate(record.parsedAt!)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            if (record.rehabCycle > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      '${record.rehabCycle}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      '康复天数',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(ParsedResultData result, bool isElderMode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.medical_information,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  '核心提醒',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...result.advices.map((advice) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(advice.priority),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              advice.typeName,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                            Text(
                              advice.content,
                              style: TextStyle(
                                fontSize: isElderMode ? 18 : 16,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildDietCard(ParsedResultData result, bool isElderMode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.restaurant, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  '饮食禁忌',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: result.dietTaboos
                  .map((taboo) => Chip(
                        label: Text(
                          taboo,
                          style: TextStyle(
                            fontSize: isElderMode ? 16 : 14,
                          ),
                        ),
                        backgroundColor: Colors.orange.withValues(alpha: 0.1),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(ParsedResultData result, bool isElderMode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.directions_run, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  '运动限制',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            Text(
              result.exerciseLimit,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 16,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecheckCard(ParsedResultData result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.event, color: Colors.purple),
            const SizedBox(width: 8),
            const Text(
              '复查时间',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              result.recheckTime,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginalCard(MedicalRecord record) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  '原始内容',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            if (record.originalText.isNotEmpty)
              Text(
                record.originalText,
                style: const TextStyle(fontSize: 14, height: 1.5),
              )
            else
              Text(
                '文件: ${record.fileUrl}',
                style: TextStyle(color: Colors.grey[600]),
              ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
