class AppConfig {
  // API配置 - 后端服务端口8086
  static const String apiBaseUrl = 'http://localhost:8086/api/v1';

  // 应用配置
  static const String appName = '康复陪伴助手';
  static const String appVersion = '1.0.0';

  // Web服务端口 - 前端服务端口5056
  static const int webPort = 5056;

  // 分页配置
  static const int defaultPageSize = 20;

  // 缓存配置
  static const Duration cacheDuration = Duration(minutes: 5);

  // 验证码过期时间(分钟)
  static const int smsCodeExpireMinutes = 5;

  // 开发环境标识
  static const bool isDevelopment = true;
}
