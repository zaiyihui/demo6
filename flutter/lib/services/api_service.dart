import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// API服务基类
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;
  String? _token;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        print('API Request: ${options.method} ${options.path}');
        print('Request Data: ${options.data}');
        return handler.next(options);
      },
      onError: (error, handler) {
        // 处理错误
        if (error.response != null) {
          print('API Error: ${error.response?.statusCode} ${error.response?.statusMessage}');
          print('Error Data: ${error.response?.data}');
          print('Error Path: ${error.requestOptions.path}');
        }
        return handler.next(error);
      },
    ));
  }

  /// 设置Token
  Future<void> setToken(String? token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    if (token != null) {
      await prefs.setString('token', token);
    } else {
      await prefs.remove('token');
    }
  }

  /// 获取Token
  Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    return _token;
  }

  /// 检查是否已登录
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// GET请求
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.get(path, queryParameters: queryParameters);
  }

  /// POST请求
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.post(path, data: data, queryParameters: queryParameters);
  }

  /// PUT请求
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.put(path, data: data, queryParameters: queryParameters);
  }

  /// DELETE请求
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.delete(path, data: data, queryParameters: queryParameters);
  }

  /// 上传文件
  Future<Response> uploadFile(
    String path, {
    required String filePath,
    required String fileKey,
    Map<String, dynamic>? data,
  }) async {
    final formData = FormData.fromMap({
      ...?data,
      fileKey: await MultipartFile.fromFile(filePath),
    });
    return _dio.post(path, data: formData);
  }

  /// 多文件上传
  Future<Response> uploadFiles(
    String path, {
    required List<String> filePaths,
    required String fileKey,
    Map<String, dynamic>? data,
  }) async {
    final files = filePaths
        .map((path) => MultipartFile.fromFile(path))
        .toList();
    final formData = FormData.fromMap({
      ...?data,
      fileKey: files,
    });
    return _dio.post(path, data: formData);
  }

  /// 清除Token
  Future<void> clearToken() async {
    await setToken(null);
  }
}
