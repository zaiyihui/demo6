class ApiConstants {
  // 认证
  static const String sendSms = '/auth/send_sms';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String thirdPartyLogin = '/auth/third_party_login';
  static const String register = '/auth/register';
  static const String passwordLogin = '/auth/password_login';

  // 用户
  static const String profile = '/user/profile';
  static const String updateProfile = '/user/profile';
  static const String switchMode = '/user/mode';

  // 医嘱
  static const String medicalUpload = '/medical/upload';
  static const String medicalVoice = '/medical/voice';
  static const String medicalParse = '/medical/parse';
  static const String medicalRecords = '/medical/records';
  static String medicalRecordDetail(int id) => '/medical/records/$id';

  // 用药
  static const String medications = '/medications';
  static const String medicationsToday = '/medications/today';
  static String medicationTake(int id) => '/medications/$id/take';
  static String medicationUpdate(int id) => '/medications/$id';
  static String medicationDelete(int id) => '/medications/$id';

  // 任务
  static const String tasks = '/tasks';
  static String taskUpdate(int id) => '/tasks/$id';
  static String taskDelete(int id) => '/tasks/$id';
  static String taskComplete(int id) => '/tasks/$id/complete';

  // 进度
  static const String progress = '/progress';

  // 亲友
  static const String family = '/family';
  static String familyRemove(int id) => '/family/$id';
  static String familyProgress(int familyId) => '/family/$familyId/progress';

  // 备份
  static const String backup = '/backup';

  // 手术记录
  static const String surgeryList = '/surgery';
  static String surgeryDetail(int id) => '/surgery/$id';

  // 康复进度（使用 /progress 接口）
  static const String recoveryList = '/progress';
  static String recoveryDetail(int id) => '/progress';

  // AI服务配置（腾讯混元大模型）
  static const String hunyuanEndpoint = 'https://hunyuan.tencentcloudapi.com';
  static const String hunyuanRegion = 'ap-beijing';
  static const String hunyuanModel = 'hunyuan-lite';
  static const String hunyuanAction = 'ChatCompletions';
  static const String hunyuanVersion = '2023-09-01';
}
