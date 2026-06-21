import 'package:flutter/material.dart';

/// 快速记录类型
enum QuickRecordType {
  symptom('症状记录', Icons.medical_services, Colors.red),
  medication('用药记录', Icons.medication, Colors.blue),
  diet('饮食记录', Icons.restaurant, Colors.orange),
  task('添加任务', Icons.task_alt, Colors.green);

  final String label;
  final IconData icon;
  final Color color;
  const QuickRecordType(this.label, this.icon, this.color);
}

/// 快速记录底部弹窗
class QuickRecordDialog extends StatelessWidget {
  final Function(QuickRecordType) onTypeSelected;
  final bool isElderMode;

  const QuickRecordDialog({
    super.key,
    required this.onTypeSelected,
    this.isElderMode = false,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(QuickRecordType) onTypeSelected,
    bool isElderMode = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickRecordDialog(
        onTypeSelected: onTypeSelected,
        isElderMode: isElderMode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isElderMode
              ? [Colors.white, Colors.grey[100]!]
              : [
                  const Color.fromRGBO(255, 255, 255, 0.95),
                  const Color.fromRGBO(245, 245, 245, 0.95),
                ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 拖动指示器
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 20),
              child: Column(
                children: [
                  Text(
                    '快速记录',
                    style: TextStyle(
                      fontSize: isElderMode ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isElderMode ? 24 : 16),
                  // 快捷选项网格
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: isElderMode ? 20 : 16,
                    crossAxisSpacing: isElderMode ? 20 : 16,
                    childAspectRatio: 1.5,
                    children: QuickRecordType.values.map((type) {
                      return _QuickRecordButton(
                        type: type,
                        isElderMode: isElderMode,
                        onTap: () {
                          Navigator.pop(context);
                          onTypeSelected(type);
                        },
                      );
                    }).toList(),
                  ),
                  SizedBox(height: isElderMode ? 24 : 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickRecordButton extends StatelessWidget {
  final QuickRecordType type;
  final bool isElderMode;
  final VoidCallback onTap;

  const _QuickRecordButton({
    required this.type,
    required this.isElderMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
        child: Container(
          decoration: BoxDecoration(
            color: type.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
            border: Border.all(
              color: type.color.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                type.icon,
                size: isElderMode ? 40 : 32,
                color: type.color,
              ),
              SizedBox(height: isElderMode ? 12 : 8),
              Text(
                type.label,
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 16,
                  fontWeight: FontWeight.w600,
                  color: type.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
