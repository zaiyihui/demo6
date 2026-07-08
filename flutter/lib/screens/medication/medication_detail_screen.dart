import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/risk_warning.dart';

class MedicationDetailScreen extends StatelessWidget {
  const MedicationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isElderMode = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('药品详情', style: TextStyle(fontSize: isElderMode ? 22 : 18)),
        backgroundColor: isElderMode ? AppColors.backgroundLight : Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(isElderMode ? 20 : 16),
        children: [
          _MedicationHeader(isElderMode: isElderMode),
          const SizedBox(height: 24),
          _InfoSection(
            title: '基本信息',
            isElderMode: isElderMode,
            children: [
              _InfoRow(label: '药品名称', value: '阿莫西林胶囊', isElderMode: isElderMode),
              _InfoRow(label: '规格', value: '0.5g/粒', isElderMode: isElderMode),
              _InfoRow(label: '生产厂家', value: '广州白云山制药股份有限公司', isElderMode: isElderMode),
              _InfoRow(label: '批准文号', value: '国药准字H44021518', isElderMode: isElderMode),
            ],
          ),
          const SizedBox(height: 20),
          _InfoSection(
            title: '用法用量',
            isElderMode: isElderMode,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isElderMode ? 8 : 0),
                child: Text(
                  '口服。一次0.5g，每6～8小时1次，一日剂量不超过4g。小儿一日剂量按体重每千克20～40mg，每8小时1次；3个月以下婴儿一日剂量按体重每千克30mg，每12小时1次；或遵医嘱。',
                  style: TextStyle(fontSize: isElderMode ? 16 : 14, height: 1.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _InfoSection(
            title: '注意事项',
            isElderMode: isElderMode,
            children: [
              _WarningItem(icon: Icons.warning, text: '对青霉素类药物过敏者禁用', isElderMode: isElderMode),
              _WarningItem(icon: Icons.info, text: '传染性单核细胞增多症患者应用本品易发生皮疹，应避免使用', isElderMode: isElderMode),
              _WarningItem(icon: Icons.info, text: '疗程较长患者应检查肝、肾功能和血常规', isElderMode: isElderMode),
              _WarningItem(icon: Icons.info, text: '阿莫西林可导致采用Benedict或Fehling试剂的尿糖试验出现假阳性', isElderMode: isElderMode),
            ],
          ),
          const SizedBox(height: 20),
          _InfoSection(
            title: '不良反应',
            isElderMode: isElderMode,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isElderMode ? 8 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('1. 过敏反应：', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
                    Text('皮疹、药物热和哮喘等，偶见过敏性休克。', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                    const SizedBox(height: 8),
                    Text('2. 消化系统反应：', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
                    Text('恶心、呕吐、腹泻及假膜性肠炎等。', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                    const SizedBox(height: 8),
                    Text('3. 血液系统反应：', style: TextStyle(fontSize: isElderMode ? 16 : 14, fontWeight: FontWeight.bold)),
                    Text('偶见贫血、血小板减少、嗜酸性粒细胞增多等。', style: TextStyle(fontSize: isElderMode ? 16 : 14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              ),
            ),
            child: Text('设置提醒', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: isElderMode ? 16 : 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
              ),
            ),
            child: Text('返回', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
          const SizedBox(height: 20),
          MedicationRiskWarning(isElderMode: isElderMode),
          MedicalDisclaimer(isElderMode: isElderMode),
        ],
      ),
    );
  }
}

class _MedicationHeader extends StatelessWidget {
  final bool isElderMode;

  const _MedicationHeader({required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
      ),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 24 : 20),
        child: Row(
          children: [
            Container(
              width: isElderMode ? 100 : 80,
              height: isElderMode ? 100 : 80,
              decoration: BoxDecoration(
                color: AppColors.medicationPink.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
              ),
              child: Icon(Icons.medication, size: isElderMode ? 50 : 40, color: AppColors.medicationPink),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('阿莫西林胶囊', style: TextStyle(fontSize: isElderMode ? 22 : 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('抗生素类药物', style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: isElderMode ? 12 : 8, vertical: isElderMode ? 6 : 4),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                        ),
                        child: Text('处方药', style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.green[700])),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: isElderMode ? 12 : 8, vertical: isElderMode ? 6 : 4),
                        decoration: BoxDecoration(
                          color: Colors.orange[100],
                          borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
                        ),
                        child:
                            Text('需遵医嘱', style: TextStyle(fontSize: isElderMode ? 14 : 12, color: Colors.orange[700])),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final bool isElderMode;
  final List<Widget> children;

  const _InfoSection({required this.title, required this.isElderMode, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      child: Padding(
        padding: EdgeInsets.all(isElderMode ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: isElderMode ? 18 : 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isElderMode;

  const _InfoRow({required this.label, required this.value, required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 6),
      child: Row(
        children: [
          Text('$label：', style: TextStyle(fontSize: isElderMode ? 16 : 14, color: Colors.grey[500])),
          Expanded(child: Text(value, style: TextStyle(fontSize: isElderMode ? 16 : 14))),
        ],
      ),
    );
  }
}

class _WarningItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isElderMode;

  const _WarningItem({required this.icon, required this.text, required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: isElderMode ? 20 : 16, color: icon == Icons.warning ? Colors.orange[600] : Colors.blue[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: isElderMode ? 16 : 14))),
        ],
      ),
    );
  }
}
