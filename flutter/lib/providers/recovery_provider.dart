import 'package:flutter/foundation.dart';
import '../models/recovery.dart';
import '../services/recovery_service.dart';

/// 康复进度状态管理
class RecoveryProvider with ChangeNotifier {
  final RecoveryService _service = RecoveryService();

  RecoveryProgress? _currentProgress;
  final List<RecoveryProgress> _progressList = [];
  bool _isLoading = false;

  RecoveryProgress? get currentProgress => _currentProgress;
  List<RecoveryProgress> get progressList => _progressList;
  bool get isLoading => _isLoading;

  /// 加载用户康复进度
  Future<void> loadUserProgress() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentProgress = await _service.getUserProgress();
    } catch (e) {
      debugPrint('加载康复进度失败: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 更新康复进度
  Future<bool> updateProgress({
    int? completedDays,
    int? totalDays,
    String? currentPhase,
  }) async {
    final success = await _service.updateProgress(
      completedDays: completedDays,
      totalDays: totalDays,
      currentPhase: currentPhase,
    );
    if (success) {
      await loadUserProgress();
    }
    return success;
  }

  /// 添加康复记录（更新进度数据）
  Future<bool> addProgress(RecoveryProgress progress) async {
    // 由于后端 /progress 是单一记录，我们使用 updateProgress 来同步数据
    return await updateProgress(
      completedDays: progress.completedDays,
      currentPhase: progress.symptoms,
    );
  }

  /// 生成康复计划
  List<RecoveryMilestone> generateMilestones(int surgeryType) {
    switch (surgeryType) {
      case 0: // 心脏手术
        return [
          RecoveryMilestone(
            title: '术后监护',
            description: '在ICU监护，稳定生命体征',
            daysAfterSurgery: 0,
            completed: true,
          ),
          RecoveryMilestone(
            title: '下床活动',
            description: '在医护人员指导下开始下床活动',
            daysAfterSurgery: 3,
          ),
          RecoveryMilestone(
            title: '康复训练',
            description: '开始心脏康复训练计划',
            daysAfterSurgery: 7,
          ),
          RecoveryMilestone(
            title: '出院准备',
            description: '评估出院条件，准备出院',
            daysAfterSurgery: 14,
          ),
          RecoveryMilestone(
            title: '术后复查',
            description: '术后30天复查，评估恢复情况',
            daysAfterSurgery: 30,
          ),
        ];
      case 1: // 骨科手术
        return [
          RecoveryMilestone(
            title: '术后固定',
            description: '保持固定，减轻疼痛',
            daysAfterSurgery: 0,
            completed: true,
          ),
          RecoveryMilestone(
            title: '被动活动',
            description: '在医生指导下进行被动关节活动',
            daysAfterSurgery: 5,
          ),
          RecoveryMilestone(
            title: '主动训练',
            description: '开始主动康复训练',
            daysAfterSurgery: 14,
          ),
          RecoveryMilestone(
            title: '负重训练',
            description: '逐渐增加负重训练',
            daysAfterSurgery: 30,
          ),
          RecoveryMilestone(
            title: '功能恢复',
            description: '恢复正常活动能力',
            daysAfterSurgery: 90,
          ),
        ];
      default:
        return [
          RecoveryMilestone(
            title: '术后恢复',
            description: '术后休息，观察恢复情况',
            daysAfterSurgery: 0,
            completed: true,
          ),
          RecoveryMilestone(
            title: '早期活动',
            description: '开始早期康复活动',
            daysAfterSurgery: 3,
          ),
          RecoveryMilestone(
            title: '康复训练',
            description: '进行康复训练',
            daysAfterSurgery: 7,
          ),
          RecoveryMilestone(
            title: '出院',
            description: '评估后出院',
            daysAfterSurgery: 10,
          ),
          RecoveryMilestone(
            title: '复查',
            description: '术后复查',
            daysAfterSurgery: 30,
          ),
        ];
    }
  }
}
