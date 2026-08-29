import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/medication_provider.dart';
import '../../providers/mode_provider.dart';
import '../../models/medication.dart';
import 'add_medication_screen.dart';
import 'medication_interaction_screen.dart';
import '../../widgets/empty_state.dart';

/// 用药列表页面（按治疗阶段分组）
class MedicationListScreen extends StatefulWidget {
  const MedicationListScreen({super.key});

  @override
  State<MedicationListScreen> createState() => _MedicationListScreenState();
}

class _MedicationListScreenState extends State<MedicationListScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<MedicationProvider>().loadMedications();
  }

  Map<TreatmentPhase, List<Medication>> _groupByPhase(List<Medication> medications) {
    final groups = <TreatmentPhase, List<Medication>>{};
    for (final phase in TreatmentPhase.values) {
      groups[phase] = [];
    }
    for (final med in medications) {
      groups[med.treatmentPhase]!.add(med);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final medicationProvider = context.watch<MedicationProvider>();
    final isElderMode = context.watch<ModeProvider>().isElderMode;
    final medications = medicationProvider.medications;
    final groupedMedications = _groupByPhase(medications);

    return Scaffold(
      appBar: AppBar(
        title: Text('用药管理', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        actions: [
          IconButton(
            icon: Icon(Icons.warning, size: isElderMode ? 28 : 24),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MedicationInteractionScreen()),
            ),
          ),
        ],
      ),
      body: medications.isEmpty
          ? MedicationEmptyState(
              isElderMode: isElderMode,
              onAddMedication: () => _addMedication(context),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: EdgeInsets.all(isElderMode ? 20 : 16),
                itemCount: TreatmentPhase.values.length,
                itemBuilder: (context, index) {
                  final phase = TreatmentPhase.values[index];
                  final phaseMedications = groupedMedications[phase]!;
                  if (phaseMedications.isEmpty) return const SizedBox.shrink();
                  return _PhaseGroup(
                    phase: phase,
                    medications: phaseMedications,
                    onTake: (id) => medicationProvider.takeMedication(id),
                    onDelete: (id) => _deleteMedication(id),
                    onEdit: (med) => _editMedication(context, med),
                    isElderMode: isElderMode,
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addMedication(context),
        mini: false,
        elevation: isElderMode ? 8 : 6,
        child: Icon(Icons.add, size: isElderMode ? 36 : 24),
      ),
    );
  }

  void _addMedication(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
    );
  }

  void _editMedication(BuildContext context, Medication med) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(medication: med),
      ),
    );
  }

  Future<void> _deleteMedication(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除确认'),
        content: const Text('确定要删除这个药品吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<MedicationProvider>().deleteMedication(id);
    }
  }
}

class _PhaseGroup extends StatelessWidget {
  final TreatmentPhase phase;
  final List<Medication> medications;
  final void Function(int) onTake;
  final void Function(int) onDelete;
  final void Function(Medication) onEdit;
  final bool isElderMode;

  const _PhaseGroup({
    required this.phase,
    required this.medications,
    required this.onTake,
    required this.onDelete,
    required this.onEdit,
    required this.isElderMode,
  });

  Color _getPhaseColor(TreatmentPhase phase) {
    switch (phase) {
      case TreatmentPhase.preoperative:
        return Colors.blue;
      case TreatmentPhase.postoperative:
        return Colors.green;
      case TreatmentPhase.rehabilitation:
        return Colors.orange;
      case TreatmentPhase.maintenance:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: isElderMode ? 12 : 8, left: isElderMode ? 8 : 4),
          child: Row(
            children: [
              Container(
                width: isElderMode ? 8 : 6,
                height: isElderMode ? 24 : 20,
                color: _getPhaseColor(phase),
                margin: EdgeInsets.only(right: isElderMode ? 12 : 8),
              ),
              Text(
                phase.name,
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(width: isElderMode ? 12 : 8),
              Text(
                '${medications.length}种药品',
                style: TextStyle(
                  fontSize: isElderMode ? 16 : 13,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
        ...medications.map((med) => _MedicationListItem(
              medication: med,
              onTake: () => onTake(med.id),
              onDelete: () => onDelete(med.id),
              onEdit: () => onEdit(med),
              isElderMode: isElderMode,
            )),
        SizedBox(height: isElderMode ? 20 : 16),
      ],
    );
  }
}

class _MedicationListItem extends StatelessWidget {
  final Medication medication;
  final VoidCallback onTake;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final bool isElderMode;

  const _MedicationListItem({
    required this.medication,
    required this.onTake,
    required this.onDelete,
    required this.onEdit,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: isElderMode ? 12 : 8),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getMedicationIcon(medication.usageType),
                  color: Theme.of(context).colorScheme.primary,
                  size: isElderMode ? 32 : 24,
                ),
                SizedBox(width: isElderMode ? 12 : 8),
                Expanded(
                  child: Text(
                    medication.name,
                    style: TextStyle(
                      fontSize: isElderMode ? 22 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: isElderMode ? 24 : 20),
                          SizedBox(width: isElderMode ? 12 : 8),
                          Text('编辑', style: TextStyle(fontSize: isElderMode ? 18 : 14)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: isElderMode ? 24 : 20),
                          SizedBox(width: isElderMode ? 12 : 8),
                          Text('删除', style: TextStyle(color: Colors.red, fontSize: isElderMode ? 18 : 14)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                ),
              ],
            ),
            SizedBox(height: isElderMode ? 12 : 8),
            Text(
              '${medication.dosage} · ${medication.usageTypeName}',
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                color: Colors.grey[600],
              ),
            ),
            Text(
              medication.frequency,
              style: TextStyle(
                fontSize: isElderMode ? 18 : 14,
                color: Colors.grey[600],
              ),
            ),
            if (medication.reminderTimes.isNotEmpty) ...[
              SizedBox(height: isElderMode ? 12 : 8),
              Wrap(
                spacing: 8,
                children: medication.reminderTimes
                    .map((time) => Chip(
                          label: Text(time, style: TextStyle(fontSize: isElderMode ? 16 : 12)),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
            if (medication.hasVideo) ...[
              SizedBox(height: isElderMode ? 16 : 12),
              OutlinedButton.icon(
                onPressed: () => _showVideo(context),
                icon: Icon(Icons.play_circle_outline, size: isElderMode ? 24 : 20),
                label: Text('使用视频', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
              ),
            ],
            SizedBox(height: isElderMode ? 16 : 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTake,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
                ),
                child: Text('标记已服用', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMedicationIcon(MedicationUsageType type) {
    switch (type) {
      case MedicationUsageType.oral:
        return Icons.medication;
      case MedicationUsageType.earDrops:
        return Icons.hearing;
      case MedicationUsageType.topical:
        return Icons.handyman;
      case MedicationUsageType.eyeDrops:
        return Icons.remove_red_eye;
    }
  }

  void _showVideo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('视频功能开发中')),
    );
  }
}
