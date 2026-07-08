import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mode_provider.dart';
import '../../widgets/effects/liquid_glass.dart';
import '../../models/patient_profile.dart';
import '../../config/theme.dart';

/// 个人康复档案页面
class PatientArchiveScreen extends StatelessWidget {
  const PatientArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人康复档案'),
        centerTitle: true,
      ),
      body: Container(
        decoration: isElderMode
            ? null
            : BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.archiveTeal.withValues(alpha: 0.06),
                    AppColors.primaryGreen.withValues(alpha: 0.04),
                    AppColors.accentBlue.withValues(alpha: 0.04),
                  ],
                ),
              ),
        color: isElderMode ? AppColors.backgroundLight : null,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 患者资料卡片
              _ProfileCard(isElderMode: isElderMode),
              SizedBox(height: isElderMode ? 24 : 16),

              // 康复手册模块
              _HandbookCard(isElderMode: isElderMode),
              SizedBox(height: isElderMode ? 24 : 16),

              // 病历中心模块
              _MedicalRecordsCard(isElderMode: isElderMode),
              SizedBox(height: isElderMode ? 24 : 16),

              // 康复阶段信息
              _RecoveryStageCard(isElderMode: isElderMode),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final bool isElderMode;

  const _ProfileCard({required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      isElderMode: isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isElderMode ? 16 : 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Icon(
                  Icons.person,
                  size: isElderMode ? 40 : 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              SizedBox(width: isElderMode ? 16 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '个人资料',
                      style: TextStyle(
                        fontSize: isElderMode ? 22 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: isElderMode ? 4 : 2),
                    Text(
                      '完整的患者档案',
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400], size: isElderMode ? 32 : 24),
            ],
          ),
          SizedBox(height: isElderMode ? 20 : 16),
          _InfoRow(label: '诊断详情', value: '请完善诊断信息', isElderMode: isElderMode),
          _InfoRow(label: '手术日期', value: '请填写手术日期', isElderMode: isElderMode),
          _InfoRow(label: '主刀医师', value: '请填写医师信息', isElderMode: isElderMode),
          _InfoRow(label: '手术医院', value: '请填写医院信息', isElderMode: isElderMode),
          _InfoRow(label: '既往用药', value: '暂无记录', isElderMode: isElderMode),
          SizedBox(height: isElderMode ? 16 : 12),
          ElevatedButton.icon(
            onPressed: () => _showEditProfileDialog(context),
            icon: Icon(isElderMode ? Icons.edit : Icons.edit, size: isElderMode ? 24 : 20),
            label: Text('编辑档案', style: TextStyle(fontSize: isElderMode ? 18 : 14)),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final modeProvider = context.read<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(isElderMode ? 32 : 24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 20),
              child: Row(
                children: [
                  Text(
                    '编辑个人档案',
                    style: TextStyle(
                      fontSize: isElderMode ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: isElderMode ? 28 : 24),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isElderMode ? 24 : 20),
                child: Column(
                  children: [
                    const _EditField(label: '诊断详情', hint: '请输入诊断信息'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '手术日期', hint: '请选择日期'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '主刀医师', hint: '请输入医师姓名'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '医师职称', hint: '如：主任医师'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '手术医院', hint: '请输入医院名称'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '手术类型', hint: '如：腹腔镜手术'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '过敏史', hint: '请输入过敏史（如无请填写"无"）'),
                    SizedBox(height: isElderMode ? 20 : 16),
                    const _EditField(label: '慢性病史', hint: '请输入慢性病史（如无请填写"无"）'),
                    SizedBox(height: isElderMode ? 32 : 24),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('档案已保存')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, isElderMode ? 64 : 56),
                      ),
                      child: Text('保存', style: TextStyle(fontSize: isElderMode ? 20 : 18)),
                    ),
                  ],
                ),
              ),
            ),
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

  const _InfoRow({
    required this.label,
    required this.value,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isElderMode ? 100 : 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final String hint;

  const _EditField({
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final modeProvider = context.watch<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isElderMode ? 16 : 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: isElderMode ? 12 : 8),
        TextField(
          style: TextStyle(fontSize: isElderMode ? 18 : 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: isElderMode ? 18 : 16),
          ),
        ),
      ],
    );
  }
}

class _HandbookCard extends StatelessWidget {
  final bool isElderMode;

  const _HandbookCard({required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      isElderMode: isElderMode,
      child: InkWell(
        onTap: () => _showHandbookDialog(context),
        borderRadius: BorderRadius.circular(isElderMode ? 24 : 16),
        child: Padding(
          padding: EdgeInsets.all(isElderMode ? 4 : 2),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(isElderMode ? 16 : 12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Icon(
                  Icons.menu_book,
                  size: isElderMode ? 40 : 32,
                  color: Colors.blue,
                ),
              ),
              SizedBox(width: isElderMode ? 16 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '康复手册',
                      style: TextStyle(
                        fontSize: isElderMode ? 22 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: isElderMode ? 4 : 2),
                    Text(
                      '查阅《术后康复完整指南》',
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400], size: isElderMode ? 32 : 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showHandbookDialog(BuildContext context) {
    final modeProvider = context.read<ModeProvider>();
    final isElderMode = modeProvider.isElderMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(isElderMode ? 32 : 24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(isElderMode ? 24 : 20),
              child: Row(
                children: [
                  Icon(Icons.menu_book, size: isElderMode ? 28 : 24, color: Colors.blue),
                  SizedBox(width: isElderMode ? 12 : 8),
                  Text(
                    '术后康复完整指南',
                    style: TextStyle(
                      fontSize: isElderMode ? 24 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: isElderMode ? 28 : 24),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isElderMode ? 24 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HandbookSection(
                      title: '第一章：术后早期护理（1-7天）',
                      content: '''
【日常护理】
• 保持伤口清洁干燥，定期更换敷料
• 在家人帮助下适当翻身，防止褥疮
• 保持充足休息，避免过度劳累

【饮食注意】
• 以流质或半流质食物为主
• 多饮水，帮助排出麻醉药物
• 避免辛辣、油腻、生冷食物

【康复训练】
• 在医护人员指导下进行深呼吸练习
• 适度活动四肢，促进血液循环
• 不要急于下床活动''',
                      isElderMode: isElderMode,
                    ),
                    SizedBox(height: isElderMode ? 24 : 16),
                    _HandbookSection(
                      title: '第二章：术后恢复期（8-30天）',
                      content: '''
【日常护理】
• 逐步增加活动量，但仍需注意休息
• 伤口护理，保持清洁
• 观察有无异常分泌物

【饮食注意】
• 可逐步恢复正常饮食
• 保证蛋白质、维生素摄入
• 继续避免刺激性食物

【康复训练】
• 开始简单的康复训练
• 在可承受范围内增加活动
• 记录身体反应''',
                      isElderMode: isElderMode,
                    ),
                    SizedBox(height: isElderMode ? 24 : 16),
                    _HandbookSection(
                      title: '第三章：术后稳定期（31-90天）',
                      content: '''
【日常护理】
• 基本恢复正常生活节奏
• 定期复查，遵医嘱用药
• 保持良好作息

【饮食注意】
• 均衡营养，适当进补
• 多吃新鲜蔬菜水果
• 避免烟酒

【康复训练】
• 根据身体状况逐步增加运动量
• 坚持康复训练
• 如有不适及时就医''',
                      isElderMode: isElderMode,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HandbookSection extends StatelessWidget {
  final String title;
  final String content;
  final bool isElderMode;

  const _HandbookSection({
    required this.title,
    required this.content,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isElderMode ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
        SizedBox(height: isElderMode ? 12 : 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isElderMode ? 20 : 16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
          ),
          child: Text(
            content,
            style: TextStyle(
              fontSize: isElderMode ? 16 : 14,
              height: 1.8,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

class _MedicalRecordsCard extends StatelessWidget {
  final bool isElderMode;

  const _MedicalRecordsCard({required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      isElderMode: isElderMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isElderMode ? 16 : 12),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
                ),
                child: Icon(
                  Icons.folder_special,
                  size: isElderMode ? 40 : 32,
                  color: Colors.purple,
                ),
              ),
              SizedBox(width: isElderMode ? 16 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '病历中心',
                      style: TextStyle(
                        fontSize: isElderMode ? 22 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: isElderMode ? 4 : 2),
                    Text(
                      '安全存放重要医疗文件',
                      style: TextStyle(
                        fontSize: isElderMode ? 16 : 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 20 : 16),
          Wrap(
            spacing: isElderMode ? 12 : 8,
            runSpacing: isElderMode ? 12 : 8,
            children: [
              _RecordTypeChip(
                icon: Icons.description,
                label: '诊断证明',
                onTap: () {},
                isElderMode: isElderMode,
              ),
              _RecordTypeChip(
                icon: Icons.summarize,
                label: '出院小结',
                onTap: () {},
                isElderMode: isElderMode,
              ),
              _RecordTypeChip(
                icon: Icons.article,
                label: '电子病历',
                onTap: () {},
                isElderMode: isElderMode,
              ),
              _RecordTypeChip(
                icon: Icons.upload_file,
                label: '上传文件',
                onTap: () {},
                isElderMode: isElderMode,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordTypeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isElderMode;

  const _RecordTypeChip({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isElderMode,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isElderMode ? 20 : 16,
          vertical: isElderMode ? 12 : 10,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(isElderMode ? 20 : 16),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: isElderMode ? 24 : 20, color: Colors.purple),
            SizedBox(width: isElderMode ? 8 : 6),
            Text(
              label,
              style: TextStyle(
                fontSize: isElderMode ? 16 : 14,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryStageCard extends StatelessWidget {
  final bool isElderMode;

  const _RecoveryStageCard({required this.isElderMode});

  @override
  Widget build(BuildContext context) {
    // 假设术后30天
    final stageInfo = RecoveryStageInfo.getInfo(30);

    return LiquidGlassCard(
      isElderMode: isElderMode,
      borderColor: Colors.green.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline, color: Colors.green, size: isElderMode ? 28 : 24),
              SizedBox(width: isElderMode ? 12 : 8),
              Text(
                '当前康复阶段',
                style: TextStyle(
                  fontSize: isElderMode ? 20 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: isElderMode ? 16 : 12),
          Container(
            padding: EdgeInsets.all(isElderMode ? 16 : 12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: isElderMode ? 32 : 24),
                SizedBox(width: isElderMode ? 12 : 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stageInfo.stage,
                        style: TextStyle(
                          fontSize: isElderMode ? 18 : 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                        ),
                      ),
                      Text(
                        '术后第30天',
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isElderMode ? 16 : 12),
          Text(
            stageInfo.description,
            style: TextStyle(
              fontSize: isElderMode ? 16 : 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          SizedBox(height: isElderMode ? 16 : 12),
          Text(
            '康复建议：',
            style: TextStyle(
              fontSize: isElderMode ? 16 : 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: isElderMode ? 8 : 6),
          ...stageInfo.tips.take(3).map((tip) => Padding(
                padding: EdgeInsets.symmetric(vertical: isElderMode ? 4 : 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check, size: isElderMode ? 20 : 16, color: Colors.green),
                    SizedBox(width: isElderMode ? 8 : 6),
                    Expanded(
                      child: Text(
                        tip,
                        style: TextStyle(
                          fontSize: isElderMode ? 16 : 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
