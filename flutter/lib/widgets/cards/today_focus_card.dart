import 'package:flutter/material.dart';
import '../../models/medical_record.dart';

/// 今日重点卡片
class TodayFocusCard extends StatelessWidget {
  final MedicalRecord? record;
  final bool isElderMode;

  const TodayFocusCard({
    super.key,
    this.record,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isElderMode ? 18.0 : 14.0;
    final advices = record?.parsedResult?.advices ?? [];

    // 取前3条高优先级提醒
    final topAdvices = advices.where((a) => a.priority <= 2).take(3).toList();

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Colors.orange,
                  size: isElderMode ? 28 : 24,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Text(
                  '今日重点',
                  style: TextStyle(
                    fontSize: fontSize + 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (topAdvices.isEmpty)
              Text(
                '暂无重点提醒\n请先上传并解析医嘱',
                style: TextStyle(
                  fontSize: fontSize,
                  color: Colors.grey[500],
                ),
              )
            else
              ...topAdvices.map((advice) => Padding(
                    padding: EdgeInsets.only(bottom: isElderMode ? 16 : 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: isElderMode ? 8 : 6,
                          height: isElderMode ? 8 : 6,
                          margin: EdgeInsets.only(top: isElderMode ? 10 : 8),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(advice.priority),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: isElderMode ? 12 : 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                advice.typeName,
                                style: TextStyle(
                                  fontSize: isElderMode ? 14 : 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                              Text(
                                advice.content,
                                style: TextStyle(
                                  fontSize: fontSize,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),

            if (isElderMode && topAdvices.isNotEmpty) ...[
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => _speakAll(context, topAdvices),
                icon: const Icon(Icons.volume_up),
                label: const Text('语音朗读'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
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

  void _speakAll(BuildContext context, List<AdviceItem> advices) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('语音朗读功能开发中')),
    );
  }
}
