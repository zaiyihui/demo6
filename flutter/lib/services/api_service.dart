import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../utils/error_handler.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;
  String? _token;
  String? _refreshToken;

  final FlutterSecureStorage _storage;

  ApiService._internal() : _storage = const FlutterSecureStorage() {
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
        debugPrint('API Request: ${options.method} ${options.path}');
        if (options.data != null) {
          debugPrint('Request Data: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('API Response: ${response.statusCode} ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        if (error.response != null) {
          debugPrint('API Error: ${error.response?.statusCode} ${error.response?.statusMessage}');
          debugPrint('Error Data: ${error.response?.data}');
          debugPrint('Error Path: ${error.requestOptions.path}');

          if (error.response?.statusCode == 401 && _refreshToken != null) {
            _handleTokenRefresh(error, handler);
            return;
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<void> _handleTokenRefresh(DioException error, ErrorInterceptorHandler handler) async {
    try {
      final refreshResponse = await _dio.post(
        '/auth/refresh_token',
        data: {'refresh_token': _refreshToken},
      );

      if (refreshResponse.data['code'] == 0) {
        final newToken = refreshResponse.data['data']['token'];
        final newRefreshToken = refreshResponse.data['data']['refresh_token'];

        await setTokens(newToken, newRefreshToken);

        final options = error.requestOptions;
        options.headers['Authorization'] = 'Bearer $newToken';

        final retryResponse = await _dio.request(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            headers: options.headers,
            method: options.method,
          ),
        );

        return handler.resolve(retryResponse);
      }
    } catch (e) {
      debugPrint('Token refresh failed: $e');
    }

    return handler.next(error);
  }

  Future<void> setTokens(String? accessToken, String? refreshToken) async {
    _token = accessToken;
    _refreshToken = refreshToken;
    if (accessToken != null) {
      await _storage.write(key: 'token', value: accessToken);
    } else {
      await _storage.delete(key: 'token');
    }
    if (refreshToken != null) {
      await _storage.write(key: 'refresh_token', value: refreshToken);
    } else {
      await _storage.delete(key: 'refresh_token');
    }
  }

  Future<void> setToken(String? token) async {
    await setTokens(token, null);
  }

  Future<String?> getToken() async {
    if (_token != null) return _token;
    _token = await _storage.read(key: 'token');
    return _token;
  }

  Future<String?> getRefreshToken() async {
    if (_refreshToken != null) return _refreshToken;
    _refreshToken = await _storage.read(key: 'refresh_token');
    return _refreshToken;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.post(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.put(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.delete(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> uploadFile(
    String path, {
    required String filePath,
    required String fileKey,
    required String fileName,
    Map<String, dynamic>? data,
    List<int>? fileBytes,
  }) async {
    late MultipartFile multipartFile;
    
    if (kIsWeb && fileBytes != null) {
      multipartFile = MultipartFile.fromBytes(
        fileBytes,
        filename: fileName,
      );
    } else {
      multipartFile = await MultipartFile.fromFile(
        filePath,
        filename: fileName,
      );
    }
    
    final formData = FormData.fromMap({
      ...?data,
      fileKey: multipartFile,
    });
    return _dio.post(path, data: formData);
  }

  Future<Response> uploadFiles(
    String path, {
    required List<String> filePaths,
    required String fileKey,
    required List<String> fileNames,
    Map<String, dynamic>? data,
    List<List<int>>? fileBytesList,
  }) async {
    late List<MultipartFile> files;
    
    if (kIsWeb && fileBytesList != null) {
      files = fileBytesList
          .asMap()
          .entries
          .map((entry) => MultipartFile.fromBytes(
                entry.value,
                filename: fileNames[entry.key],
              ))
          .toList();
    } else {
      files = await Future.wait(
        filePaths.asMap().entries.map((entry) => MultipartFile.fromFile(
              entry.value,
              filename: fileNames[entry.key],
            )),
      );
    }
    
    final formData = FormData.fromMap({
      ...?data,
      fileKey: files,
    });
    return _dio.post(path, data: formData);
  }

  Future<void> clearToken() async {
    await setTokens(null, null);
  }

  AppError parseError(dynamic error) {
    return AppError.fromDioError(error);
  }
}