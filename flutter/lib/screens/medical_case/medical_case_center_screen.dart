import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/medical_case_provider.dart';
import '../../models/medical_report.dart';
import '../../models/medical_case.dart';
import '../../utils/file_utils.dart';

class MedicalCaseCenterScreen extends StatefulWidget {
  const MedicalCaseCenterScreen({super.key});

  @override
  State<MedicalCaseCenterScreen> createState() => _MedicalCaseCenterScreenState();
}

class _MedicalCaseCenterScreenState extends State<MedicalCaseCenterScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MedicalCaseProvider>(context, listen: false).loadAllData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('病案中心'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '报告管理'),
            Tab(text: '疾病历史'),
            Tab(text: '手术记录'),
            Tab(text: '智能分析'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          ReportManagementTab(),
          DiseaseHistoryTab(),
          SurgeryHistoryTab(),
          SmartAnalysisTab(),
        ],
      ),
    );
  }
}

class ReportManagementTab extends StatefulWidget {
  const ReportManagementTab({super.key});

  @override
  State<ReportManagementTab> createState() => _ReportManagementTabState();
}

class _ReportManagementTabState extends State<ReportManagementTab> {
  final TextEditingController _searchController = TextEditingController();
  ReportType? _selectedType;
  bool _showOnlyCompleted = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicalCaseProvider>(
      builder: (context, provider, child) {
        final reports = provider.filteredReports;
        final isLoading = provider.isLoading;

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: '搜索报告名称...',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setFilter(_selectedType, '', _showOnlyCompleted);
                        },
                      ),
                    ),
                    onChanged: (value) {
                      provider.setFilter(_selectedType, value, _showOnlyCompleted);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<ReportType>(
                          initialValue: _selectedType,
                          hint: const Text('全部类型'),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('全部类型')),
                            ...ReportType.values.map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                )),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedType = value);
                            provider.setFilter(value, _searchController.text, _showOnlyCompleted);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _showOnlyCompleted ? '已完成' : '全部状态',
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: '全部状态', child: Text('全部状态')),
                            DropdownMenuItem(value: '已完成', child: Text('已完成')),
                            DropdownMenuItem(value: '分析中', child: Text('分析中')),
                          ],
                          onChanged: (value) {
                            setState(() => _showOnlyCompleted = value == '已完成');
                            provider.setFilter(_selectedType, _searchController.text, value == '已完成');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : reports.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.file_copy, size: 64, color: Colors.grey),
                              const SizedBox(height: 16),
                              const Text('暂无报告'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => _showUploadDialog(context),
                                child: const Text('上传报告'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: reports.length,
                          itemBuilder: (context, index) {
                            final report = reports[index];
                            return ReportCard(report: report);
                          },
                        ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _showUploadDialog(context),
                      child: const Text('上传单份报告'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _showBatchUploadDialog(context),
                      child: const Text('批量上传'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showUploadDialog(BuildContext context) {
    ReportType? selectedType;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('上传报告'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('请选择报告类型：'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: ReportType.values.map((type) {
                      return FilterChip(
                        label: Text(type.label),
                        selected: selectedType == type,
                        onSelected: (selected) {
                          setState(() => selectedType = selected ? type : null);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (selectedType != null) {
                      _pickAndUploadFile(selectedType!);
                    }
                  },
                  child: const Text('选择文件'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showBatchUploadDialog(BuildContext context) {
    ReportType? selectedType;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('批量上传报告'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('请选择报告类型：'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: ReportType.values.map((type) {
                      return FilterChip(
                        label: Text(type.label),
                        selected: selectedType == type,
                        onSelected: (selected) {
                          setState(() => selectedType = selected ? type : null);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (selectedType != null) {
                      _pickAndUploadFiles(selectedType!);
                    }
                  },
                  child: const Text('选择文件'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _pickAndUploadFile(ReportType type) async {
    final provider = Provider.of<MedicalCaseProvider>(context, listen: false);
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile != null) {
      final file = FileUtils.fromXFile(xFile);
      if (file != null) {
        provider.uploadReport(file, type);
      }
    }
  }

  Future<void> _pickAndUploadFiles(ReportType type) async {
    final provider = Provider.of<MedicalCaseProvider>(context, listen: false);
    final picker = ImagePicker();
    final xFiles = await picker.pickMultiImage();
    if (xFiles.isNotEmpty) {
      final files = xFiles.map((x) => FileUtils.fromXFile(x)).whereType<PlatformFile>().toList();
      if (files.isNotEmpty) {
        provider.uploadReports(files, type);
      }
    }
  }
}

class ReportCard extends StatelessWidget {
  final MedicalReport report;

  const ReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: _buildReportIcon(report.type),
        title: Text(report.fileName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${report.type.label} · ${report.type.category}'),
            Text(report.uploadedAt.toString().split(' ')[0]),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: report.status == ReportStatus.completed ? Colors.green[100] : Colors.orange[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                report.status.label,
                style: TextStyle(
                  color: report.status == ReportStatus.completed ? Colors.green : Colors.orange,
                  fontSize: 12,
                ),
              ),
            ),
            PopupMenuButton<String>(
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'view', child: Text('查看详情')),
                PopupMenuItem(value: 'delete', child: Text('删除')),
              ],
              onSelected: (value) {
                if (value == 'view') {
                  _showReportDetail(context, report);
                } else if (value == 'delete') {
                  Provider.of<MedicalCaseProvider>(context, listen: false).deleteReport(report.id);
                }
              },
            ),
          ],
        ),
        onTap: () => _showReportDetail(context, report),
      ),
    );
  }

  Widget _buildReportIcon(ReportType type) {
    return Icon(_getReportIconData(type), color: _getReportColor(type));
  }

  IconData _getReportIconData(ReportType type) {
    switch (type) {
      case ReportType.checkup:
        return Icons.file_copy;
      case ReportType.laboratory:
        return Icons.science;
      case ReportType.ctScan:
      case ReportType.mriScan:
      case ReportType.xRay:
        return Icons.image;
      case ReportType.pathology:
        return Icons.bug_report;
      case ReportType.dischargeSummary:
        return Icons.description;
      case ReportType.diagnosis:
        return Icons.medical_information;
      case ReportType.prescription:
        return Icons.medication;
      default:
        return Icons.file_open;
    }
  }

  Color _getReportColor(ReportType type) {
    switch (type) {
      case ReportType.checkup:
        return Colors.blue;
      case ReportType.laboratory:
        return Colors.green;
      case ReportType.ctScan:
      case ReportType.mriScan:
      case ReportType.xRay:
        return Colors.purple;
      case ReportType.pathology:
        return Colors.indigo;
      case ReportType.dischargeSummary:
        return Colors.orange;
      case ReportType.diagnosis:
        return Colors.red;
      case ReportType.prescription:
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  void _showReportDetail(BuildContext context, MedicalReport report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _buildReportIcon(report.type),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(report.fileName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('${report.type.label} · ${report.type.category}'),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: report.status == ReportStatus.completed ? Colors.green[100] : Colors.orange[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(report.status.label),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (report.status == ReportStatus.completed && report.analysis != null)
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('分析摘要', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(report.analysis!.summary),
                          const SizedBox(height: 16),
                          if (report.analysis!.healthScore != null) ...[
                            const Text('健康评分', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  report.analysis!.healthScore!,
                                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          const Text('检查指标', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          for (final finding in report.analysis!.findings)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              decoration: const BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${finding.category} - ${finding.name}'),
                                        if (finding.referenceRange != null)
                                          Text('参考范围: ${finding.referenceRange}',
                                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                  Text('${finding.value}${finding.unit ?? ''}',
                                      style: TextStyle(
                                        color: finding.status.color,
                                        fontWeight: FontWeight.bold,
                                      )),
                                  const SizedBox(width: 8),
                                  _buildFindingStatusIcon(finding.status),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          const Text('建议', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          for (final rec in report.analysis!.recommendations)
                            ListTile(
                              leading: const Icon(Icons.check_circle, color: Colors.green),
                              title: Text(rec),
                              contentPadding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                    ),
                  )
                else
                  const Center(child: Text('报告分析中，请稍后查看')),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('关闭'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFindingStatusIcon(FindingStatus status) {
    switch (status) {
      case FindingStatus.normal:
        return const Icon(Icons.check_circle, color: Colors.green, size: 16);
      case FindingStatus.low:
      case FindingStatus.high:
      case FindingStatus.abnormal:
        return const Icon(Icons.warning, color: Colors.red, size: 16);
    }
  }
}

class DiseaseHistoryTab extends StatefulWidget {
  const DiseaseHistoryTab({super.key});

  @override
  State<DiseaseHistoryTab> createState() => _DiseaseHistoryTabState();
}

class _DiseaseHistoryTabState extends State<DiseaseHistoryTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicalCaseProvider>(
      builder: (context, provider, child) {
        final diseases = provider.diseaseHistory;
        final activeDiseases = diseases.where((d) => d.isActive).toList();
        final inactiveDiseases = diseases.where((d) => !d.isActive).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: '搜索疾病名称...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: diseases.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.health_and_safety, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('暂无疾病记录'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _showAddDiseaseDialog(context),
                            child: const Text('添加疾病记录'),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      children: [
                        if (activeDiseases.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('当前疾病', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          ...activeDiseases.map((disease) => DiseaseCard(disease: disease)),
                        ],
                        if (inactiveDiseases.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('历史疾病', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          ...inactiveDiseases.map((disease) => DiseaseCard(disease: disease)),
                        ],
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () => _showAddDiseaseDialog(context),
                child: const Text('添加疾病记录'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddDiseaseDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String diseaseName = '';
    DiseaseType? diseaseType;
    String diagnosisDate = '';
    String diagnosisHospital = '';
    String doctorName = '';
    String description = '';
    String treatmentPlan = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('添加疾病记录'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(labelText: '疾病名称'),
                        validator: (value) => value!.isEmpty ? '请输入疾病名称' : null,
                        onSaved: (value) => diseaseName = value!,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<DiseaseType>(
                        initialValue: diseaseType,
                        hint: const Text('选择疾病类型'),
                        decoration: const InputDecoration(labelText: '疾病类型'),
                        items: DiseaseType.values
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() => diseaseType = value),
                        validator: (value) => value == null ? '请选择疾病类型' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '诊断日期'),
                        onSaved: (value) => diagnosisDate = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '诊断医院'),
                        onSaved: (value) => diagnosisHospital = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '主治医生'),
                        onSaved: (value) => doctorName = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '疾病描述'),
                        maxLines: 3,
                        onSaved: (value) => description = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '治疗方案'),
                        maxLines: 3,
                        onSaved: (value) => treatmentPlan = value!,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      final disease = DiseaseHistory(
                        id: 0,
                        userId: 0,
                        diseaseName: diseaseName,
                        diseaseType: diseaseType!,
                        diagnosisDate: diagnosisDate,
                        diagnosisHospital: diagnosisHospital,
                        doctorName: doctorName,
                        description: description,
                        treatmentPlan: treatmentPlan,
                        isActive: true,
                        createdAt: DateTime.now(),
                      );
                      Provider.of<MedicalCaseProvider>(context, listen: false).addDiseaseHistory(disease);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class DiseaseCard extends StatelessWidget {
  final DiseaseHistory disease;

  const DiseaseCard({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: disease.diseaseType.color.withValues(alpha: 0.2),
          child: Icon(disease.diseaseType.icon, color: disease.diseaseType.color),
        ),
        title: Text(disease.diseaseName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${disease.diseaseType.label} · ${disease.diagnosisDate ?? ''}'),
            if (disease.diagnosisHospital != null) Text('诊断医院: ${disease.diagnosisHospital}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (disease.isActive)
              const Text('治疗中', style: TextStyle(color: Colors.green))
            else
              const Text('已康复', style: TextStyle(color: Colors.grey)),
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('编辑')),
                PopupMenuItem(value: 'toggle', child: Text(disease.isActive ? '标记为康复' : '标记为治疗中')),
                const PopupMenuItem(value: 'delete', child: Text('删除')),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditDialog(context, disease);
                } else if (value == 'toggle') {
                  Provider.of<MedicalCaseProvider>(context, listen: false).updateDiseaseHistory(
                    disease.copyWith(isActive: !disease.isActive),
                  );
                } else if (value == 'delete') {
                  Provider.of<MedicalCaseProvider>(context, listen: false).deleteDiseaseHistory(disease.id);
                }
              },
            ),
          ],
        ),
        onTap: () => _showDetail(context, disease),
      ),
    );
  }

  void _showDetail(BuildContext context, DiseaseHistory disease) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: disease.diseaseType.color.withValues(alpha: 0.2),
                      child: Icon(disease.diseaseType.icon, color: disease.diseaseType.color, size: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(disease.diseaseName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(disease.diseaseType.label),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDetailRow('诊断日期', disease.diagnosisDate),
                _buildDetailRow('诊断医院', disease.diagnosisHospital),
                _buildDetailRow('主治医生', disease.doctorName),
                _buildDetailRow('疾病描述', disease.description),
                _buildDetailRow('治疗方案', disease.treatmentPlan),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('关闭'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, DiseaseHistory disease) {
    final formKey = GlobalKey<FormState>();
    String diseaseName = disease.diseaseName;
    DiseaseType diseaseType = disease.diseaseType;
    String diagnosisDate = disease.diagnosisDate ?? '';
    String diagnosisHospital = disease.diagnosisHospital ?? '';
    String doctorName = disease.doctorName ?? '';
    String description = disease.description ?? '';
    String treatmentPlan = disease.treatmentPlan ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('编辑疾病记录'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        initialValue: diseaseName,
                        decoration: const InputDecoration(labelText: '疾病名称'),
                        validator: (value) => value!.isEmpty ? '请输入疾病名称' : null,
                        onSaved: (value) => diseaseName = value!,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<DiseaseType>(
                        initialValue: diseaseType,
                        decoration: const InputDecoration(labelText: '疾病类型'),
                        items: DiseaseType.values
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() => diseaseType = value!),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: diagnosisDate,
                        decoration: const InputDecoration(labelText: '诊断日期'),
                        onSaved: (value) => diagnosisDate = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: diagnosisHospital,
                        decoration: const InputDecoration(labelText: '诊断医院'),
                        onSaved: (value) => diagnosisHospital = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: doctorName,
                        decoration: const InputDecoration(labelText: '主治医生'),
                        onSaved: (value) => doctorName = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: description,
                        decoration: const InputDecoration(labelText: '疾病描述'),
                        maxLines: 3,
                        onSaved: (value) => description = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: treatmentPlan,
                        decoration: const InputDecoration(labelText: '治疗方案'),
                        maxLines: 3,
                        onSaved: (value) => treatmentPlan = value!,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      final updatedDisease = disease.copyWith(
                        diseaseName: diseaseName,
                        diseaseType: diseaseType,
                        diagnosisDate: diagnosisDate,
                        diagnosisHospital: diagnosisHospital,
                        doctorName: doctorName,
                        description: description,
                        treatmentPlan: treatmentPlan,
                      );
                      Provider.of<MedicalCaseProvider>(context, listen: false).updateDiseaseHistory(updatedDisease);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class SurgeryHistoryTab extends StatefulWidget {
  const SurgeryHistoryTab({super.key});

  @override
  State<SurgeryHistoryTab> createState() => _SurgeryHistoryTabState();
}

class _SurgeryHistoryTabState extends State<SurgeryHistoryTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicalCaseProvider>(
      builder: (context, provider, child) {
        final surgeries = provider.surgeryHistory;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: '搜索手术名称...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: surgeries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.medical_information, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('暂无手术记录'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _showAddSurgeryDialog(context),
                            child: const Text('添加手术记录'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: surgeries.length,
                      itemBuilder: (context, index) {
                        final surgery = surgeries[index];
                        return SurgeryCard(surgery: surgery);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: () => _showAddSurgeryDialog(context),
                child: const Text('添加手术记录'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddSurgeryDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String surgeryName = '';
    SurgeryType? surgeryType;
    String surgeryDate = '';
    String hospital = '';
    String surgeonName = '';
    String surgeonTitle = '';
    String description = '';
    String preOperativeDiagnosis = '';
    String postOperativeDiagnosis = '';
    String complications = '';
    String recoveryStatus = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('添加手术记录'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(labelText: '手术名称'),
                        validator: (value) => value!.isEmpty ? '请输入手术名称' : null,
                        onSaved: (value) => surgeryName = value!,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<SurgeryType>(
                        initialValue: surgeryType,
                        hint: const Text('选择手术类型'),
                        decoration: const InputDecoration(labelText: '手术类型'),
                        items: SurgeryType.values
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() => surgeryType = value),
                        validator: (value) => value == null ? '请选择手术类型' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '手术日期'),
                        onSaved: (value) => surgeryDate = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '手术医院'),
                        onSaved: (value) => hospital = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '主刀医生'),
                        onSaved: (value) => surgeonName = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '医生职称'),
                        onSaved: (value) => surgeonTitle = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '手术描述'),
                        maxLines: 3,
                        onSaved: (value) => description = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '术前诊断'),
                        onSaved: (value) => preOperativeDiagnosis = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '术后诊断'),
                        onSaved: (value) => postOperativeDiagnosis = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '并发症'),
                        onSaved: (value) => complications = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: '恢复情况'),
                        onSaved: (value) => recoveryStatus = value!,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      final surgery = SurgeryHistory(
                        id: 0,
                        userId: 0,
                        surgeryName: surgeryName,
                        surgeryType: surgeryType!,
                        surgeryDate: surgeryDate,
                        hospital: hospital,
                        surgeonName: surgeonName,
                        surgeonTitle: surgeonTitle,
                        description: description,
                        preOperativeDiagnosis: preOperativeDiagnosis,
                        postOperativeDiagnosis: postOperativeDiagnosis,
                        complications: complications,
                        recoveryStatus: recoveryStatus,
                        createdAt: DateTime.now(),
                      );
                      Provider.of<MedicalCaseProvider>(context, listen: false).addSurgeryHistory(surgery);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class SurgeryCard extends StatelessWidget {
  final SurgeryHistory surgery;

  const SurgeryCard({super.key, required this.surgery});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.blueGrey,
          child: Icon(Icons.medical_information, color: Colors.white),
        ),
        title: Text(surgery.surgeryName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${surgery.surgeryType.label} · ${surgery.surgeryDate ?? ''}'),
            if (surgery.hospital != null) Text('手术医院: ${surgery.hospital}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('编辑')),
            PopupMenuItem(value: 'delete', child: Text('删除')),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _showEditDialog(context, surgery);
            } else if (value == 'delete') {
              Provider.of<MedicalCaseProvider>(context, listen: false).deleteSurgeryHistory(surgery.id);
            }
          },
        ),
        onTap: () => _showDetail(context, surgery),
      ),
    );
  }

  void _showDetail(BuildContext context, SurgeryHistory surgery) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.blueGrey,
                      child: Icon(Icons.medical_information, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(surgery.surgeryName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(surgery.surgeryType.label),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDetailRow('手术日期', surgery.surgeryDate),
                _buildDetailRow('手术医院', surgery.hospital),
                _buildDetailRow('主刀医生', surgery.surgeonName),
                _buildDetailRow('医生职称', surgery.surgeonTitle),
                _buildDetailRow('术前诊断', surgery.preOperativeDiagnosis),
                _buildDetailRow('术后诊断', surgery.postOperativeDiagnosis),
                _buildDetailRow('并发症', surgery.complications),
                _buildDetailRow('恢复情况', surgery.recoveryStatus),
                _buildDetailRow('手术描述', surgery.description),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('关闭'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, SurgeryHistory surgery) {
    final formKey = GlobalKey<FormState>();
    String surgeryName = surgery.surgeryName;
    SurgeryType surgeryType = surgery.surgeryType;
    String surgeryDate = surgery.surgeryDate ?? '';
    String hospital = surgery.hospital ?? '';
    String surgeonName = surgery.surgeonName ?? '';
    String surgeonTitle = surgery.surgeonTitle ?? '';
    String description = surgery.description ?? '';
    String preOperativeDiagnosis = surgery.preOperativeDiagnosis ?? '';
    String postOperativeDiagnosis = surgery.postOperativeDiagnosis ?? '';
    String complications = surgery.complications ?? '';
    String recoveryStatus = surgery.recoveryStatus ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('编辑手术记录'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        initialValue: surgeryName,
                        decoration: const InputDecoration(labelText: '手术名称'),
                        validator: (value) => value!.isEmpty ? '请输入手术名称' : null,
                        onSaved: (value) => surgeryName = value!,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<SurgeryType>(
                        initialValue: surgeryType,
                        decoration: const InputDecoration(labelText: '手术类型'),
                        items: SurgeryType.values
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ))
                            .toList(),
                        onChanged: (value) => setState(() => surgeryType = value!),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: surgeryDate,
                        decoration: const InputDecoration(labelText: '手术日期'),
                        onSaved: (value) => surgeryDate = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: hospital,
                        decoration: const InputDecoration(labelText: '手术医院'),
                        onSaved: (value) => hospital = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: surgeonName,
                        decoration: const InputDecoration(labelText: '主刀医生'),
                        onSaved: (value) => surgeonName = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: surgeonTitle,
                        decoration: const InputDecoration(labelText: '医生职称'),
                        onSaved: (value) => surgeonTitle = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: description,
                        decoration: const InputDecoration(labelText: '手术描述'),
                        maxLines: 3,
                        onSaved: (value) => description = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: preOperativeDiagnosis,
                        decoration: const InputDecoration(labelText: '术前诊断'),
                        onSaved: (value) => preOperativeDiagnosis = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: postOperativeDiagnosis,
                        decoration: const InputDecoration(labelText: '术后诊断'),
                        onSaved: (value) => postOperativeDiagnosis = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: complications,
                        decoration: const InputDecoration(labelText: '并发症'),
                        onSaved: (value) => complications = value!,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: recoveryStatus,
                        decoration: const InputDecoration(labelText: '恢复情况'),
                        onSaved: (value) => recoveryStatus = value!,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      final updatedSurgery = surgery.copyWith(
                        surgeryName: surgeryName,
                        surgeryType: surgeryType,
                        surgeryDate: surgeryDate,
                        hospital: hospital,
                        surgeonName: surgeonName,
                        surgeonTitle: surgeonTitle,
                        description: description,
                        preOperativeDiagnosis: preOperativeDiagnosis,
                        postOperativeDiagnosis: postOperativeDiagnosis,
                        complications: complications,
                        recoveryStatus: recoveryStatus,
                      );
                      Provider.of<MedicalCaseProvider>(context, listen: false).updateSurgeryHistory(updatedSurgery);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class SmartAnalysisTab extends StatelessWidget {
  const SmartAnalysisTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicalCaseProvider>(
      builder: (context, provider, child) {
        final summary = provider.caseSummary;
        final isGenerating = provider.isGeneratingSummary;
        final reports = provider.reports;
        final diseases = provider.diseaseHistory;
        final surgeries = provider.surgeryHistory;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('病案数据概览', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const Icon(Icons.file_copy, color: Colors.blue),
                                const SizedBox(height: 8),
                                Text('${reports.length}',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('检查报告'),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const Icon(Icons.health_and_safety, color: Colors.red),
                                const SizedBox(height: 8),
                                Text('${diseases.length}',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('疾病记录'),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const Icon(Icons.medical_information, color: Colors.blueGrey),
                                const SizedBox(height: 8),
                                Text('${surgeries.length}',
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('手术记录'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: isGenerating
                    ? null
                    : () {
                        Provider.of<MedicalCaseProvider>(context, listen: false).generateCaseSummary();
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: isGenerating
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 8),
                          Text('正在生成...'),
                        ],
                      )
                    : const Text('生成病案总结报告'),
              ),
              const SizedBox(height: 16),
              if (summary != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(summary.title,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text('生成时间: ${summary.generatedAt.toString().split(' ')[0]}'),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('置信度: ${(summary.confidence * 100).toInt()}%'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('总结内容', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(summary.content),
                        const SizedBox(height: 16),
                        if (summary.keyFindings.isNotEmpty) ...[
                          const Text('关键发现', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...summary.keyFindings.map((finding) => ListTile(
                                leading: const Icon(Icons.star, color: Colors.yellow),
                                title: Text(finding),
                                contentPadding: EdgeInsets.zero,
                              )),
                        ],
                        const SizedBox(height: 16),
                        if (summary.recommendations.isNotEmpty) ...[
                          const Text('建议', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...summary.recommendations.map((rec) => ListTile(
                                leading: const Icon(Icons.check_circle, color: Colors.green),
                                title: Text(rec),
                                contentPadding: EdgeInsets.zero,
                              )),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
