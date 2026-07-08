import 'package:flutter/material.dart';
import '../config/theme.dart';

class MedicalDisclaimer extends StatelessWidget {
  final bool isElderMode;

  const MedicalDisclaimer({super.key, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      margin: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: AppColors.warningBackground,
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
        border: Border.all(color: AppColors.warningIcon.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber,
            color: AppColors.warningIcon,
            size: isElderMode ? 28 : 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '医疗免责声明',
                  style: TextStyle(
                    fontSize: isElderMode ? 18 : 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.warningIcon,
                  ),
                ),
                SizedBox(height: isElderMode ? 8 : 6),
                Text(
                  '本应用提供的信息仅供参考，不能替代专业医生的诊断和治疗建议。如有身体不适，请及时就医或联系您的主治医生。',
                  style: TextStyle(
                    fontSize: isElderMode ? 15 : 12,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RiskWarningCard extends StatelessWidget {
  final String title;
  final String description;
  final String? recommendation;
  final bool isElderMode;

  const RiskWarningCard({
    super.key,
    required this.title,
    required this.description,
    this.recommendation,
    this.isElderMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      margin: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 6),
      decoration: BoxDecoration(
        color: AppColors.errorBackground,
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
        border: Border.all(color: AppColors.errorIcon.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.dangerous,
                color: AppColors.errorIcon,
                size: isElderMode ? 24 : 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.errorIcon,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 8 : 6),
          Text(
            description,
            style: TextStyle(
              fontSize: isElderMode ? 15 : 13,
              color: Colors.grey[800],
              height: 1.5,
            ),
          ),
          if (recommendation != null) ...[
            SizedBox(height: isElderMode ? 8 : 6),
            Container(
              padding: EdgeInsets.all(isElderMode ? 12 : 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(isElderMode ? 10 : 8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.primaryGreen,
                    size: isElderMode ? 20 : 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '建议：$recommendation',
                      style: TextStyle(
                        fontSize: isElderMode ? 15 : 13,
                        color: AppColors.primaryGreenDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CautionTip extends StatelessWidget {
  final String tip;
  final bool isElderMode;

  const CautionTip({super.key, required this.tip, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 6 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: AppColors.infoIcon,
            size: isElderMode ? 20 : 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: isElderMode ? 15 : 13,
                color: AppColors.infoIcon,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmergencyWarning extends StatelessWidget {
  final bool isElderMode;

  const EmergencyWarning({super.key, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 20 : 16),
      decoration: BoxDecoration(
        color: AppColors.dangerRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
        border: Border.all(color: AppColors.dangerRed, width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.circle_notifications,
                color: AppColors.dangerRed,
                size: isElderMode ? 32 : 26,
              ),
              const SizedBox(width: 12),
              Text(
                '紧急情况',
                style: TextStyle(
                  fontSize: isElderMode ? 22 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dangerRed,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          Text(
            '如出现以下情况，请立即拨打120急救电话或前往最近医院：',
            style: TextStyle(
              fontSize: isElderMode ? 16 : 14,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _EmergencyItem(text: '呼吸困难或窒息感'),
              _EmergencyItem(text: '胸痛或胸闷'),
              _EmergencyItem(text: '意识模糊或丧失'),
              _EmergencyItem(text: '严重出血无法止住'),
              _EmergencyItem(text: '肢体突然麻木或无力'),
              _EmergencyItem(text: '剧烈头痛伴呕吐'),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmergencyItem extends StatelessWidget {
  final String text;

  const _EmergencyItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, color: AppColors.dangerRed, size: 8),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        ],
      ),
    );
  }
}

class MedicationRiskWarning extends StatelessWidget {
  final bool isElderMode;

  const MedicationRiskWarning({super.key, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      margin: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: AppColors.medicationPink.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
        border: Border.all(color: AppColors.medicationPink.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medication,
                color: AppColors.medicationPink,
                size: isElderMode ? 24 : 20,
              ),
              const SizedBox(width: 8),
              Text(
                '用药安全提示',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.medicationPink,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          Column(
            children: [
              _MedicationTip(
                icon: Icons.check_circle,
                text: '严格按照医嘱或药品说明书服用',
                isElderMode: isElderMode,
              ),
              _MedicationTip(
                icon: Icons.block,
                text: '不要擅自增减剂量或停药',
                isElderMode: isElderMode,
              ),
              _MedicationTip(
                icon: Icons.warning,
                text: '注意药物过敏反应，如有不适立即停药并就医',
                isElderMode: isElderMode,
              ),
              _MedicationTip(
                icon: Icons.alarm,
                text: '按时服药，避免漏服或重复服用',
                isElderMode: isElderMode,
              ),
              _MedicationTip(
                icon: Icons.group,
                text: '如正在服用其他药物，请咨询医生或药师',
                isElderMode: isElderMode,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedicationTip extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isElderMode;

  const _MedicationTip({
    required this.icon,
    required this.text,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 6 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: isElderMode ? 18 : 14, color: AppColors.medicationPink),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: isElderMode ? 15 : 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}

class RecoveryRiskWarning extends StatelessWidget {
  final bool isElderMode;

  const RecoveryRiskWarning({super.key, this.isElderMode = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isElderMode ? 16 : 12),
      margin: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
        border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: AppColors.primaryGreen,
                size: isElderMode ? 24 : 20,
              ),
              const SizedBox(width: 8),
              Text(
                '康复训练注意事项',
                style: TextStyle(
                  fontSize: isElderMode ? 18 : 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 12 : 8),
          Column(
            children: [
              _RecoveryTip(
                icon: Icons.slow_motion_video,
                text: '循序渐进，不要急于求成',
                isElderMode: isElderMode,
              ),
              _RecoveryTip(
                icon: Icons.sentiment_dissatisfied,
                text: '如感到疼痛或不适，请立即停止休息',
                isElderMode: isElderMode,
              ),
              _RecoveryTip(
                icon: Icons.check_circle,
                text: '保持正确姿势，避免受伤',
                isElderMode: isElderMode,
              ),
              _RecoveryTip(
                icon: Icons.person,
                text: '最好在家人或康复师陪同下进行训练',
                isElderMode: isElderMode,
              ),
              _RecoveryTip(
                icon: Icons.calendar_today,
                text: '定期复查，根据恢复情况调整训练计划',
                isElderMode: isElderMode,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecoveryTip extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isElderMode;

  const _RecoveryTip({
    required this.icon,
    required this.text,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 6 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: isElderMode ? 18 : 14, color: AppColors.primaryGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: isElderMode ? 15 : 13, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
