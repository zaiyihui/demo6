import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/mode_provider.dart';
import '../../../models/surgery.dart';

class SurgeryRecordCard extends StatelessWidget {
  final SurgeryRecord record;
  final VoidCallback onTap;

  const SurgeryRecordCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    record.title,
                    style: TextStyle(
                      fontSize: isElderMode ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      record.typeName,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.local_hospital, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    record.hospital,
                    style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    '手术日期: ${record.surgeryDate.month}/${record.surgeryDate.day}/${record.surgeryDate.year}',
                    style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}