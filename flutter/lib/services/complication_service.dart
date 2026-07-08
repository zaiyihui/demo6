import 'dart:convert';
import '../models/complication.dart';
import '../models/medical_case.dart';

class ComplicationService {
  static final List<Disease> diseases = [
    Disease(
      id: 'knee_replacement',
      name: '膝关节置换手术',
      icon: '🦵',
      description: '人工膝关节置换术后并发症监测',
    ),
    Disease(
      id: 'hip_replacement',
      name: '髋关节置换手术',
      icon: '🦴',
      description: '人工髋关节置换术后并发症监测',
    ),
    Disease(
      id: 'heart_surgery',
      name: '心脏手术',
      icon: '❤️',
      description: '心脏手术后并发症监测',
    ),
    Disease(
      id: 'joint_surgery',
      name: '关节镜手术',
      icon: '🔬',
      description: '关节镜微创手术后并发症监测',
    ),
    Disease(
      id: 'coronary_bypass',
      name: '冠状动脉旁路移植术',
      icon: '🫀',
      description: '心脏搭桥手术后并发症监测',
    ),
    Disease(
      id: 'total_hip',
      name: '全髋关节置换术',
      icon: '🦾',
      description: '全髋关节置换术后并发症监测',
    ),
  ];

  static final Map<String, List<ComplicationInfo>> _complicationDatabase = {
    'knee_replacement': [
      ComplicationInfo(
        id: 'infection',
        name: '感染',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.02,
        incidenceRateDisplay: '2%',
        description: '术后切口或深部组织感染',
        clinicalManifestations: ['发热', '切口红肿', '渗液', '疼痛加剧', '皮肤温度升高'],
        riskFactors: ['糖尿病', '肥胖', '免疫功能低下', '手术时间长'],
        preventiveMeasures: ['保持切口清洁', '遵医嘱使用抗生素', '观察体温变化', '加强营养'],
        treatmentOptions: ['静脉抗生素治疗', '切开引流', '清创手术'],
        onsetTime: '术后1-30天',
        recoveryTime: '2-6周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'thrombosis',
        name: '深静脉血栓',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.08,
        incidenceRateDisplay: '8%',
        description: '下肢深静脉血栓形成',
        clinicalManifestations: ['患肢肿胀', '皮肤温度升高', '疼痛', '皮肤发红', '肢体沉重'],
        riskFactors: ['高龄', '肥胖', '制动时间长', '既往血栓史'],
        preventiveMeasures: ['早期活动', '穿戴弹力袜', '遵医嘱使用抗凝药物', '抬高患肢'],
        treatmentOptions: ['抗凝治疗', '溶栓治疗', '手术取栓'],
        onsetTime: '术后1-14天',
        recoveryTime: '4-8周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'dislocation',
        name: '假体脱位',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.015,
        incidenceRateDisplay: '1.5%',
        description: '人工膝关节假体脱位',
        clinicalManifestations: ['关节剧痛', '关节活动受限', '肢体畸形', '无法站立'],
        riskFactors: ['过度活动', '外伤', '假体位置不良'],
        preventiveMeasures: ['避免过度活动', '遵循康复指导', '避免摔倒', '使用助行器'],
        treatmentOptions: ['手法复位', '手术复位', '假体翻修'],
        onsetTime: '术后1-90天',
        recoveryTime: '4-12周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'stiffness',
        name: '关节僵硬',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.05,
        incidenceRateDisplay: '5%',
        description: '膝关节活动范围受限',
        clinicalManifestations: ['活动范围减小', '僵硬感', '下蹲困难', '上下楼梯困难'],
        riskFactors: ['术后制动时间长', '康复训练不及时', '瘢痕组织增生'],
        preventiveMeasures: ['早期康复训练', '物理治疗', '热敷', '按摩'],
        treatmentOptions: ['康复训练', '关节松动术', '手术松解'],
        onsetTime: '术后2-6周',
        recoveryTime: '2-6个月',
        severity: SeverityLevel.moderate,
        recommendedAction: '加强康复训练',
      ),
      ComplicationInfo(
        id: 'pain',
        name: '慢性疼痛',
        riskLevel: RiskLevel.low,
        incidenceRate: 0.1,
        incidenceRateDisplay: '10%',
        description: '术后持续疼痛超过3个月',
        clinicalManifestations: ['持续性疼痛', '活动后加重', '夜间痛', '影响睡眠'],
        riskFactors: ['术前疼痛', '心理因素', '神经损伤'],
        preventiveMeasures: ['疼痛管理', '心理疏导', '早期康复'],
        treatmentOptions: ['药物治疗', '物理治疗', '神经阻滞'],
        onsetTime: '术后3个月以上',
        recoveryTime: '3-12个月',
        severity: SeverityLevel.moderate,
        recommendedAction: '咨询主治医生',
      ),
    ],
    'hip_replacement': [
      ComplicationInfo(
        id: 'dislocation',
        name: '假体脱位',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.03,
        incidenceRateDisplay: '3%',
        description: '人工髋关节假体脱位',
        clinicalManifestations: ['髋关节剧痛', '活动受限', '肢体缩短', '外旋畸形', '无法站立'],
        riskFactors: ['术后早期活动', '深蹲', '盘腿坐', '外伤'],
        preventiveMeasures: ['避免深蹲', '避免盘腿坐', '使用助行器', '遵循体位限制'],
        treatmentOptions: ['手法复位', '手术复位', '假体翻修'],
        onsetTime: '术后1-90天',
        recoveryTime: '4-12周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'thrombosis',
        name: '深静脉血栓',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.06,
        incidenceRateDisplay: '6%',
        description: '下肢深静脉血栓形成',
        clinicalManifestations: ['患肢肿胀', '皮肤温度升高', '疼痛', '皮肤发红'],
        riskFactors: ['高龄', '肥胖', '制动', '既往血栓史'],
        preventiveMeasures: ['早期活动', '穿戴弹力袜', '抗凝治疗'],
        treatmentOptions: ['抗凝治疗', '溶栓治疗', '手术取栓'],
        onsetTime: '术后1-14天',
        recoveryTime: '4-8周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'infection',
        name: '感染',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.025,
        incidenceRateDisplay: '2.5%',
        description: '术后感染',
        clinicalManifestations: ['发热', '切口红肿', '渗液', '髋关节疼痛'],
        riskFactors: ['糖尿病', '肥胖', '免疫低下'],
        preventiveMeasures: ['保持清洁', '遵医嘱用药', '加强营养'],
        treatmentOptions: ['抗生素治疗', '清创', '假体取出'],
        onsetTime: '术后1-30天',
        recoveryTime: '2-8周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
    ],
    'heart_surgery': [
      ComplicationInfo(
        id: 'arrhythmia',
        name: '心律失常',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.3,
        incidenceRateDisplay: '30%',
        description: '心脏节律异常',
        clinicalManifestations: ['心悸', '胸闷', '头晕', '黑朦', '晕厥', '脉搏不规律'],
        riskFactors: ['术前心律失常', '心肌缺血', '电解质紊乱'],
        preventiveMeasures: ['监测心电图', '遵医嘱用药', '控制液体'],
        treatmentOptions: ['药物治疗', '电复律', '起搏器植入'],
        onsetTime: '术后1-7天',
        recoveryTime: '1-4周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'heart_failure',
        name: '心力衰竭',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.15,
        incidenceRateDisplay: '15%',
        description: '心脏泵血功能下降',
        clinicalManifestations: ['呼吸困难', '水肿', '乏力', '咳嗽', '粉红色泡沫痰'],
        riskFactors: ['术前心功能差', '心肌梗死', '液体超负荷'],
        preventiveMeasures: ['控制液体摄入', '遵医嘱用药', '监测体重'],
        treatmentOptions: ['利尿剂', '血管扩张剂', '正性肌力药物'],
        onsetTime: '术后1-14天',
        recoveryTime: '4-12周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'infection_heart',
        name: '感染',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.02,
        incidenceRateDisplay: '2%',
        description: '胸骨切口或心内膜感染',
        clinicalManifestations: ['发热', '切口红肿', '渗液', '胸痛'],
        riskFactors: ['糖尿病', '肥胖', '免疫低下'],
        preventiveMeasures: ['保持清洁', '抗生素预防', '加强营养'],
        treatmentOptions: ['抗生素治疗', '清创'],
        onsetTime: '术后1-30天',
        recoveryTime: '2-6周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'stroke',
        name: '脑卒中',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.02,
        incidenceRateDisplay: '2%',
        description: '脑部血管堵塞或出血',
        clinicalManifestations: ['肢体无力', '言语不清', '口角歪斜', '意识模糊'],
        riskFactors: ['高龄', '高血压', '房颤', '颈动脉狭窄'],
        preventiveMeasures: ['控制血压', '抗凝治疗', '早期活动'],
        treatmentOptions: ['溶栓治疗', '抗血小板治疗', '康复训练'],
        onsetTime: '术后1-7天',
        recoveryTime: '3-12个月',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
    ],
    'joint_surgery': [
      ComplicationInfo(
        id: 'infection_joint',
        name: '关节感染',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.01,
        incidenceRateDisplay: '1%',
        description: '关节内感染',
        clinicalManifestations: ['关节肿胀', '疼痛', '发热', '活动受限'],
        riskFactors: ['无菌操作不当', '糖尿病', '免疫低下'],
        preventiveMeasures: ['无菌操作', '抗生素预防', '术后护理'],
        treatmentOptions: ['抗生素治疗', '关节冲洗', '清创手术'],
        onsetTime: '术后1-14天',
        recoveryTime: '2-8周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'stiffness_joint',
        name: '关节僵硬',
        riskLevel: RiskLevel.low,
        incidenceRate: 0.08,
        incidenceRateDisplay: '8%',
        description: '关节活动受限',
        clinicalManifestations: ['活动范围减小', '僵硬感', '疼痛'],
        riskFactors: ['术后制动', '康复不及时', '瘢痕增生'],
        preventiveMeasures: ['早期康复训练', '物理治疗'],
        treatmentOptions: ['康复训练', '关节松动术'],
        onsetTime: '术后2-6周',
        recoveryTime: '2-6个月',
        severity: SeverityLevel.moderate,
        recommendedAction: '加强康复训练',
      ),
      ComplicationInfo(
        id: 'fluid_collection',
        name: '关节积液',
        riskLevel: RiskLevel.low,
        incidenceRate: 0.05,
        incidenceRateDisplay: '5%',
        description: '关节内液体积聚',
        clinicalManifestations: ['关节肿胀', '疼痛', '活动受限', '波动感'],
        riskFactors: ['手术创伤', '炎症反应'],
        preventiveMeasures: ['加压包扎', '早期活动'],
        treatmentOptions: ['穿刺抽液', '加压包扎', '抗炎治疗'],
        onsetTime: '术后3-7天',
        recoveryTime: '1-3周',
        severity: SeverityLevel.mild,
        recommendedAction: '咨询主治医生',
      ),
    ],
    'coronary_bypass': [
      ComplicationInfo(
        id: 'graft_failure',
        name: '桥血管堵塞',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.1,
        incidenceRateDisplay: '10%',
        description: '冠状动脉旁路移植血管堵塞',
        clinicalManifestations: ['胸痛', '胸闷', '呼吸困难', '心悸', '心绞痛复发'],
        riskFactors: ['高血脂', '吸烟', '糖尿病', '手术技术'],
        preventiveMeasures: ['戒烟', '控制血脂', '抗血小板治疗', '健康饮食'],
        treatmentOptions: ['药物治疗', '再次手术', '支架植入'],
        onsetTime: '术后1-365天',
        recoveryTime: '4-12周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'bleeding',
        name: '术后出血',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.05,
        incidenceRateDisplay: '5%',
        description: '手术部位出血或渗血',
        clinicalManifestations: ['伤口渗血', '胸痛', '呼吸困难', '血压下降'],
        riskFactors: ['抗凝药物', '凝血功能异常', '手术创伤'],
        preventiveMeasures: ['监测引流', '止血药物', '输血'],
        treatmentOptions: ['保守治疗', '再次手术止血'],
        onsetTime: '术后1-7天',
        recoveryTime: '2-4周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'pneumonia',
        name: '肺部感染',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.08,
        incidenceRateDisplay: '8%',
        description: '术后肺部感染',
        clinicalManifestations: ['发热', '咳嗽', '咳痰', '呼吸困难'],
        riskFactors: ['高龄', '吸烟', '术前肺部疾病'],
        preventiveMeasures: ['深呼吸训练', '戒烟', '抗生素预防'],
        treatmentOptions: ['抗生素治疗', '雾化吸入', '氧疗'],
        onsetTime: '术后1-14天',
        recoveryTime: '2-6周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
    ],
    'total_hip': [
      ComplicationInfo(
        id: 'dislocation_total',
        name: '假体脱位',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.02,
        incidenceRateDisplay: '2%',
        description: '全髋关节假体脱位',
        clinicalManifestations: ['髋关节剧痛', '活动受限', '肢体缩短', '外旋畸形'],
        riskFactors: ['术后早期活动', '体位不当', '外伤'],
        preventiveMeasures: ['遵循体位限制', '使用助行器', '避免深蹲'],
        treatmentOptions: ['手法复位', '手术复位'],
        onsetTime: '术后1-90天',
        recoveryTime: '4-12周',
        severity: SeverityLevel.severe,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'leg_length',
        name: '下肢不等长',
        riskLevel: RiskLevel.low,
        incidenceRate: 0.1,
        incidenceRateDisplay: '10%',
        description: '双下肢长度不一致',
        clinicalManifestations: ['跛行', '骨盆倾斜', '腰背疼痛'],
        riskFactors: ['术前下肢不等长', '假体位置'],
        preventiveMeasures: ['精确测量', '术中调整'],
        treatmentOptions: ['垫高鞋垫', '手术矫正'],
        onsetTime: '术后即刻',
        recoveryTime: '3-6个月',
        severity: SeverityLevel.moderate,
        recommendedAction: '咨询主治医生',
      ),
    ],
  };

  static final Map<String, List<ComplicationInfo>> _diseaseComplications = {
    '冠心病': [
      ComplicationInfo(
        id: 'angina',
        name: '心绞痛',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.4,
        incidenceRateDisplay: '40%',
        description: '心肌缺血引起的胸痛',
        clinicalManifestations: ['胸痛', '胸闷', '压榨感', '向左肩放射', '呼吸困难'],
        riskFactors: ['劳累', '情绪激动', '饱餐', '寒冷'],
        preventiveMeasures: ['避免劳累', '控制情绪', '规律服药'],
        treatmentOptions: ['硝酸酯类药物', '休息', 'PCI手术'],
        onsetTime: '随时',
        recoveryTime: '数分钟-数小时',
        severity: SeverityLevel.severe,
        recommendedAction: '立即休息并服药，如不缓解立即就医',
      ),
      ComplicationInfo(
        id: 'mi',
        name: '心肌梗死',
        riskLevel: RiskLevel.critical,
        incidenceRate: 0.15,
        incidenceRateDisplay: '15%',
        description: '冠状动脉完全堵塞导致心肌坏死',
        clinicalManifestations: ['剧烈胸痛', '大汗', '呼吸困难', '恶心呕吐', '濒死感'],
        riskFactors: ['斑块破裂', '血栓形成', '劳累'],
        preventiveMeasures: ['规律服药', '戒烟', '控制危险因素'],
        treatmentOptions: ['溶栓治疗', 'PCI', 'CABG'],
        onsetTime: '突然',
        recoveryTime: '数周至数月',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即拨打急救电话',
      ),
    ],
    '高血压': [
      ComplicationInfo(
        id: 'hypertensive_crisis',
        name: '高血压危象',
        riskLevel: RiskLevel.critical,
        incidenceRate: 0.02,
        incidenceRateDisplay: '2%',
        description: '血压急剧升高伴靶器官损害',
        clinicalManifestations: ['剧烈头痛', '恶心呕吐', '视力模糊', '意识模糊', '胸痛'],
        riskFactors: ['停药', '情绪激动', '应激'],
        preventiveMeasures: ['规律服药', '监测血压', '避免诱因'],
        treatmentOptions: ['紧急降压', '住院治疗'],
        onsetTime: '突然',
        recoveryTime: '1-2周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
      ComplicationInfo(
        id: 'heart_damage',
        name: '高血压性心脏病',
        riskLevel: RiskLevel.medium,
        incidenceRate: 0.2,
        incidenceRateDisplay: '20%',
        description: '长期高血压导致心脏结构改变',
        clinicalManifestations: ['心悸', '胸闷', '呼吸困难', '水肿'],
        riskFactors: ['血压控制不佳', '病程长'],
        preventiveMeasures: ['控制血压', '定期检查'],
        treatmentOptions: ['降压药物', '心脏保护药物'],
        onsetTime: '长期',
        recoveryTime: '长期管理',
        severity: SeverityLevel.severe,
        recommendedAction: '定期复查',
      ),
    ],
    '糖尿病': [
      ComplicationInfo(
        id: 'hypoglycemia',
        name: '低血糖',
        riskLevel: RiskLevel.high,
        incidenceRate: 0.3,
        incidenceRateDisplay: '30%',
        description: '血糖过低',
        clinicalManifestations: ['心慌', '手抖', '出汗', '头晕', '意识模糊'],
        riskFactors: ['用药过量', '进食不足', '运动过度'],
        preventiveMeasures: ['规律进食', '监测血糖', '随身携带糖果'],
        treatmentOptions: ['补充糖分', '调整用药'],
        onsetTime: '突然',
        recoveryTime: '数分钟-数小时',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即补充糖分',
      ),
      ComplicationInfo(
        id: 'hyperglycemia',
        name: '高血糖危象',
        riskLevel: RiskLevel.critical,
        incidenceRate: 0.05,
        incidenceRateDisplay: '5%',
        description: '血糖极度升高',
        clinicalManifestations: ['多饮', '多尿', '体重下降', '恶心呕吐', '意识模糊'],
        riskFactors: ['用药不足', '感染', '应激'],
        preventiveMeasures: ['规律用药', '监测血糖', '预防感染'],
        treatmentOptions: ['胰岛素治疗', '补液'],
        onsetTime: '数小时-数天',
        recoveryTime: '1-2周',
        severity: SeverityLevel.lifeThreatening,
        recommendedAction: '立即就医',
      ),
    ],
  };

  static List<Disease> getDiseases() {
    return diseases;
  }

  static Future<List<ComplicationInfo>> getComplications(String diseaseId) async {
    return _complicationDatabase[diseaseId] ?? [];
  }

  static Future<List<ComplicationInfo>> getDiseaseRelatedComplications(String diseaseName) async {
    return _diseaseComplications[diseaseName] ?? [];
  }

  static Future<ComplicationAnalysisResult> analyzeComplications({
    required Disease disease,
    required List<String> selectedSymptoms,
    List<SurgeryHistory>? surgeryHistory,
    List<DiseaseHistory>? diseaseHistory,
  }) async {
    List<ComplicationInfo> complications = [];

    if (disease.id.isNotEmpty) {
      complications = await getComplications(disease.id);
    }

    if (diseaseHistory != null) {
      for (final diseaseRecord in diseaseHistory) {
        final diseaseComplications = await getDiseaseRelatedComplications(diseaseRecord.diseaseName);
        complications.addAll(diseaseComplications);
      }
    }

    if (surgeryHistory != null) {
      for (final surgery in surgeryHistory) {
        final surgeryDisease = diseases.firstWhere(
          (d) =>
              d.name == surgery.surgeryName ||
              surgery.surgeryName.contains(d.name) ||
              d.name.contains(surgery.surgeryName),
          orElse: () => Disease(id: '', name: '', icon: '', description: ''),
        );
        if (surgeryDisease.id.isNotEmpty) {
          final surgeryComplications = await getComplications(surgeryDisease.id);
          complications.addAll(surgeryComplications);
        }
      }
    }

    complications = complications.toSet().toList();

    final matchedComplications = <ComplicationInfo>[];
    final matchedSymptomsMap = <String, List<String>>{};

    for (final complication in complications) {
      final matchedSymptoms = <String>[];
      for (final manifestation in complication.clinicalManifestations) {
        for (final symptom in selectedSymptoms) {
          if (symptom.toLowerCase().contains(manifestation.toLowerCase()) ||
              manifestation.toLowerCase().contains(symptom.toLowerCase())) {
            matchedSymptoms.add(symptom);
            break;
          }
        }
      }

      if (matchedSymptoms.isNotEmpty) {
        matchedComplications.add(complication);
        matchedSymptomsMap[complication.id] = matchedSymptoms;
      }
    }

    matchedComplications.sort((a, b) {
      final aSeverity = a.riskLevel.index;
      final bSeverity = b.riskLevel.index;
      if (aSeverity != bSeverity) return bSeverity - aSeverity;
      final aMatchCount = (matchedSymptomsMap[a.id]?.length ?? 0);
      final bMatchCount = (matchedSymptomsMap[b.id]?.length ?? 0);
      return bMatchCount - aMatchCount;
    });

    String overallRisk = '低风险';
    int highCount = 0;
    int mediumCount = 0;

    for (final comp in matchedComplications) {
      if (comp.riskLevel == RiskLevel.high || comp.riskLevel == RiskLevel.critical) {
        highCount++;
      } else if (comp.riskLevel == RiskLevel.medium) {
        mediumCount++;
      }
    }

    if (highCount >= 1) {
      overallRisk = highCount >= 2 ? '极高风险' : '高风险';
    } else if (mediumCount >= 2) {
      overallRisk = '中风险';
    } else if (mediumCount >= 1 || matchedComplications.isNotEmpty) {
      overallRisk = '低风险';
    }

    final recommendations = <String>[];
    if (overallRisk == '极高风险') {
      recommendations.add('⚠️ 紧急情况！请立即前往医院就诊');
      recommendations.add('携带好所有病历资料和检查报告');
      recommendations.add('告知医生您的症状和手术/疾病史');
    } else if (overallRisk == '高风险') {
      recommendations.add('建议立即就医检查');
      recommendations.add('携带好手术相关资料');
      recommendations.add('告知医生您的具体症状');
    } else if (overallRisk == '中风险') {
      recommendations.add('密切观察症状变化');
      recommendations.add('如有加重请及时就医');
      recommendations.add('可以先联系主治医生咨询');
    } else {
      recommendations.add('继续保持康复训练');
      recommendations.add('定期复诊');
      recommendations.add('如有新症状出现请及时记录');
    }

    for (final comp in matchedComplications.take(3)) {
      if (comp.recommendedAction != null) {
        recommendations.add('针对${comp.name}：${comp.recommendedAction}');
      }
    }

    final associatedHistory = <String>[];
    if (surgeryHistory != null && surgeryHistory.isNotEmpty) {
      associatedHistory.addAll(surgeryHistory.map((s) => '手术：${s.surgeryName}（${s.surgeryDate}）'));
    }
    if (diseaseHistory != null && diseaseHistory.isNotEmpty) {
      associatedHistory.addAll(diseaseHistory.map((d) => '疾病：${d.diseaseName}'));
    }

    return ComplicationAnalysisResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      analysisTime: DateTime.now(),
      uploadedFiles: [],
      userDescription: '',
      confidence: _calculateConfidence(matchedComplications, selectedSymptoms),
      complications: matchedComplications,
      postoperativeSymptoms: [],
      overallRiskAssessment: overallRisk,
      recommendations: recommendations,
      diseaseName: disease.name,
      overallRisk: overallRisk,
      hadSurgery: surgeryHistory != null && surgeryHistory.isNotEmpty,
      surgeryType: surgeryHistory?.first.surgeryName,
    );
  }

  static double _calculateConfidence(List<ComplicationInfo> matchedComplications, List<String> selectedSymptoms) {
    if (matchedComplications.isEmpty) return 0.3;

    int totalMatches = 0;
    int totalManifestations = 0;

    for (final comp in matchedComplications) {
      totalManifestations += comp.clinicalManifestations.length;
      for (final manifestation in comp.clinicalManifestations) {
        if (selectedSymptoms.any((s) =>
            s.toLowerCase().contains(manifestation.toLowerCase()) ||
            manifestation.toLowerCase().contains(s.toLowerCase()))) {
          totalMatches++;
        }
      }
    }

    final symptomMatchRate = totalMatches / totalManifestations;
    final complicationCountBonus = matchedComplications.length * 0.1;

    return (symptomMatchRate * 0.7 + complicationCountBonus).clamp(0.3, 0.95);
  }

  static Future<List<ComplicationInfo>> generateSmartAlerts({
    required List<SurgeryHistory>? surgeryHistory,
    required List<DiseaseHistory>? diseaseHistory,
    required List<String>? recentSymptoms,
  }) async {
    final alerts = <ComplicationInfo>[];

    if (surgeryHistory != null) {
      for (final surgery in surgeryHistory) {
        final surgeryDateStr = surgery.surgeryDate ?? DateTime.now().toIso8601String().split('T').first;
        final daysSinceSurgery = DateTime.now().difference(DateTime.parse(surgeryDateStr)).inDays;

        final surgeryDisease = diseases.firstWhere(
          (d) =>
              d.name == surgery.surgeryName ||
              surgery.surgeryName.contains(d.name) ||
              d.name.contains(surgery.surgeryName),
          orElse: () => Disease(id: '', name: '', icon: '', description: ''),
        );

        if (surgeryDisease.id.isNotEmpty) {
          final complications = await getComplications(surgeryDisease.id);

          for (final comp in complications) {
            if (isInRiskWindow(daysSinceSurgery, comp.onsetTime)) {
              if (recentSymptoms != null && recentSymptoms.isNotEmpty) {
                for (final symptom in recentSymptoms) {
                  if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
                    alerts.add(comp);
                    break;
                  }
                }
              } else {
                alerts.add(comp);
              }
            }
          }
        }
      }
    }

    if (diseaseHistory != null) {
      for (final disease in diseaseHistory.where((d) => d.isActive)) {
        final diseaseComplications = await getDiseaseRelatedComplications(disease.diseaseName);

        if (recentSymptoms != null && recentSymptoms.isNotEmpty) {
          for (final comp in diseaseComplications) {
            for (final symptom in recentSymptoms) {
              if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
                alerts.add(comp);
                break;
              }
            }
          }
        } else {
          alerts.addAll(diseaseComplications);
        }
      }
    }

    alerts.sort((a, b) => b.riskLevel.index - a.riskLevel.index);

    return alerts.toSet().toList().take(5).toList();
  }

  static bool isInRiskWindow(int daysSinceEvent, String onsetTime) {
    if (onsetTime.isEmpty) return true;

    if (onsetTime.contains('术后')) {
      final timeStr = onsetTime.replaceAll('术后', '');
      if (timeStr.contains('天')) {
        final days = int.tryParse(timeStr.replaceAll('天', '')) ?? 0;
        return daysSinceEvent <= days;
      }
      if (timeStr.contains('-')) {
        final parts = timeStr.split('-');
        final start = int.tryParse(parts[0]) ?? 0;
        final end = int.tryParse(parts[1].replaceAll('天', '')) ?? 365;
        return daysSinceEvent >= start && daysSinceEvent <= end;
      }
    }

    return true;
  }

  static List<String> getSymptomRecommendations(String symptom) {
    final recommendations = <String>{};

    for (final complications in _complicationDatabase.values) {
      for (final comp in complications) {
        if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
          if (comp.preventiveMeasures.isNotEmpty) {
            recommendations.addAll(comp.preventiveMeasures);
          }
        }
      }
    }

    for (final complications in _diseaseComplications.values) {
      for (final comp in complications) {
        if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
          if (comp.preventiveMeasures.isNotEmpty) {
            recommendations.addAll(comp.preventiveMeasures);
          }
        }
      }
    }

    return recommendations.toList().take(5).toList();
  }

  static String encryptAnalysisResult(ComplicationAnalysisResult result) {
    return base64Encode(utf8.encode(jsonEncode(result.toJson())));
  }

  static ComplicationAnalysisResult? decryptAnalysisResult(String encrypted) {
    try {
      final jsonString = utf8.decode(base64Decode(encrypted));
      final json = jsonDecode(jsonString);
      return ComplicationAnalysisResult.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  static Future<List<ComplicationInfo>> findComplicationsBySymptom(String symptom) async {
    final matched = <ComplicationInfo>{};

    for (final complications in _complicationDatabase.values) {
      for (final comp in complications) {
        if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
          matched.add(comp);
        }
      }
    }

    for (final complications in _diseaseComplications.values) {
      for (final comp in complications) {
        if (comp.clinicalManifestations.any((m) => symptom.contains(m) || m.contains(symptom))) {
          matched.add(comp);
        }
      }
    }

    return matched.toList();
  }
}
