import 'env_development.dart';
import 'env_production.dart';

class AppConfig {
  static const String appName = '康复陪伴助手';
  static const String appVersion = '1.0.0';
  static const int webPort = 5056;
  static const int defaultPageSize = 20;
  static const Duration cacheDuration = Duration(minutes: 5);
  static const int smsCodeExpireMinutes = 5;

  static const bool isDevelopment = bool.fromEnvironment('dart.vm.product', defaultValue: true) == false;

  static String get apiBaseUrl => isDevelopment ? DevelopmentConfig.apiBaseUrl : ProductionConfig.apiBaseUrl;
  static bool get useMockData => isDevelopment ? DevelopmentConfig.useMockData : ProductionConfig.useMockData;
  static bool get enableLogging => isDevelopment ? DevelopmentConfig.enableLogging : ProductionConfig.enableLogging;
  static String get environment => isDevelopment ? DevelopmentConfig.environment : ProductionConfig.environment;
}
