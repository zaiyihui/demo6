import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../providers/recovery_provider.dart';
import '../../widgets/risk_warning.dart';

class RecoveryPlanScreen extends StatelessWidget {
  final int surgeryType;

  const RecoveryPlanScreen({super.key, required this.surgeryType});

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final recoveryProvider = context.read<RecoveryProvider>();
    final milestones = recoveryProvider.generateMilestones(surgeryType);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '康复计划',
          style: TextStyle(fontSize: isElderMode ? 22 : 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 16),
              child: Column(
                children: [
                  Text(
                    '个性化康复计划',
                    style: TextStyle(
                      fontSize: isElderMode ? 20 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('根据您的手术类型，我们为您制定了以下康复计划'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer),
                      const SizedBox(width: 8),
                      Text(
                        '预计恢复周期: ${milestones.last.daysAfterSurgery}天',
                        style: TextStyle(fontSize: isElderMode ? 16 : 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...milestones.asMap().entries.map((entry) {
            final milestone = entry.value;

            return Card(
              child: Padding(
                padding: EdgeInsets.all(isElderMode ? 20 : 16),
                child: Row(
                  children: [
                    Container(
                      width: isElderMode ? 40 : 32,
                      height: isElderMode ? 40 : 32,
                      decoration: BoxDecoration(
                        color: milestone.completed ? Colors.green : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        milestone.completed ? Icons.check : Icons.circle,
                        color: milestone.completed ? Colors.white : Colors.grey[600],
                        size: isElderMode ? 24 : 18,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                milestone.title,
                                style: TextStyle(
                                  fontSize: isElderMode ? 18 : 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '术后${milestone.daysAfterSurgery}天',
                                style: TextStyle(
                                  fontSize: isElderMode ? 14 : 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            milestone.description,
                            style: TextStyle(
                              fontSize: isElderMode ? 14 : 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          RecoveryRiskWarning(isElderMode: isElderMode),
          MedicalDisclaimer(isElderMode: isElderMode),
        ],
      ),
    );
  }
}
