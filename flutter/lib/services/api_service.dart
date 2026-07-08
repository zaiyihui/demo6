import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../utils/error_handler.dart';

class CacheEntry {
  final Response response;
  final DateTime timestamp;
  final Duration ttl;

  CacheEntry({
    required this.response,
    required this.timestamp,
    required this.ttl,
  });
}

class CachePolicy {
  final Duration short;
  final Duration medium;
  final Duration long;

  const CachePolicy({
    this.short = const Duration(minutes: 1),
    this.medium = const Duration(minutes: 5),
    this.long = const Duration(minutes: 30),
  });
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  factory ApiService.test({bool useStorage = true}) => ApiService._internal(useStorage: useStorage);

  late Dio _dio;
  String? _token;
  String? _refreshToken;

  final FlutterSecureStorage? _storage;
  final Map<String, CacheEntry> _cache = {};
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, Future<Response>> _pendingRequests = {};
  final CachePolicy _cachePolicy = const CachePolicy();

  final Set<String> _shortCachePaths = {
    '/dashboard',
    '/symptoms/stats',
    '/progress',
  };

  final Set<String> _longCachePaths = {
    '/medications/interactions',
    '/tasks',
    '/family',
  };

  ApiService._internal({bool useStorage = true}) : _storage = useStorage ? const FlutterSecureStorage() : null {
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
        final cacheKey = _generateCacheKey(response.requestOptions);
        if (response.requestOptions.extra['cache'] == true) {
          final ttl = _getCacheDuration(response.requestOptions.path);
          _cache[cacheKey] = CacheEntry(
            response: response,
            timestamp: DateTime.now(),
            ttl: ttl,
          );
        }
        _removePendingRequest(cacheKey);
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
        final cacheKey = _generateCacheKey(error.requestOptions);
        _removePendingRequest(cacheKey);
        return handler.next(error);
      },
    ));

    _startCacheCleanup();
  }

  Duration _getCacheDuration(String path) {
    for (final shortPath in _shortCachePaths) {
      if (path.contains(shortPath)) {
        return _cachePolicy.short;
      }
    }
    for (final longPath in _longCachePaths) {
      if (path.contains(longPath)) {
        return _cachePolicy.long;
      }
    }
    return _cachePolicy.medium;
  }

  void _startCacheCleanup() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(minutes: 10));
      _cleanupExpiredCache();
      return true;
    });
  }

  void _cleanupExpiredCache() {
    final now = DateTime.now();
    final expiredKeys = <String>[];
    for (final entry in _cache.entries) {
      final age = now.difference(entry.value.timestamp);
      if (age > entry.value.ttl) {
        expiredKeys.add(entry.key);
      }
    }
    for (final key in expiredKeys) {
      _cache.remove(key);
    }
    if (expiredKeys.isNotEmpty) {
      debugPrint('Cleaned up ${expiredKeys.length} expired cache entries');
    }
  }

  String _generateCacheKey(RequestOptions options) {
    String key = '${options.method}_${options.path}';
    if (options.queryParameters.isNotEmpty) {
      key += '_${options.queryParameters.toString()}';
    }
    return key;
  }

  void _removePendingRequest(String key) {
    _pendingRequests.remove(key);
    _cancelTokens.remove(key);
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
    if (_storage != null) {
      if (accessToken != null) {
        await _storage!.write(key: 'token', value: accessToken);
      } else {
        await _storage!.delete(key: 'token');
      }
      if (refreshToken != null) {
        await _storage!.write(key: 'refresh_token', value: refreshToken);
      } else {
        await _storage!.delete(key: 'refresh_token');
      }
    }
  }

  Future<void> setToken(String? token) async {
    await setTokens(token, null);
  }

  Future<String?> getToken() async {
    if (_token != null) return _token;
    if (_storage != null) {
      _token = await _storage!.read(key: 'token');
    }
    return _token;
  }

  Future<String?> getRefreshToken() async {
    if (_refreshToken != null) return _refreshToken;
    if (_storage != null) {
      _refreshToken = await _storage!.read(key: 'refresh_token');
    }
    return _refreshToken;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool cache = false,
    int maxRetries = 0,
    Duration? customCacheDuration,
  }) async {
    final cacheKey = _generateCacheKey(RequestOptions(
      path: path,
      method: 'GET',
      queryParameters: queryParameters,
    ));

    if (cache) {
      final cachedEntry = _cache[cacheKey];
      if (cachedEntry != null) {
        final age = DateTime.now().difference(cachedEntry.timestamp);
        final effectiveTtl = customCacheDuration ?? cachedEntry.ttl;
        if (age < effectiveTtl) {
          debugPrint('Cache hit for $path (age: ${age.inSeconds}s, ttl: ${effectiveTtl.inSeconds}s)');
          return cachedEntry.response;
        } else {
          _cache.remove(cacheKey);
        }
      }
    }

    if (_pendingRequests.containsKey(cacheKey)) {
      return _pendingRequests[cacheKey]!;
    }

    final cancelToken = CancelToken();
    _cancelTokens[cacheKey] = cancelToken;

    Future<Response> request() async {
      int attempts = 0;
      while (attempts <= maxRetries) {
        try {
          return await _dio.get(path, queryParameters: queryParameters, cancelToken: cancelToken);
        } catch (e) {
          attempts++;
          if (attempts > maxRetries) rethrow;
          debugPrint('Retry attempt $attempts for $path');
          await Future.delayed(Duration(milliseconds: attempts * 500));
        }
      }
      throw Exception('Max retries exceeded');
    }

    final future = request();
    _pendingRequests[cacheKey] = future;

    try {
      return await future;
    } finally {
      _removePendingRequest(cacheKey);
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    int maxRetries = 0,
  }) async {
    final cacheKey = _generateCacheKey(RequestOptions(
      path: path,
      method: 'POST',
      queryParameters: queryParameters,
      data: data,
    ));

    if (_pendingRequests.containsKey(cacheKey)) {
      return _pendingRequests[cacheKey]!;
    }

    final cancelToken = CancelToken();
    _cancelTokens[cacheKey] = cancelToken;

    Future<Response> request() async {
      int attempts = 0;
      while (attempts <= maxRetries) {
        try {
          return await _dio.post(path, data: data, queryParameters: queryParameters, cancelToken: cancelToken);
        } catch (e) {
          attempts++;
          if (attempts > maxRetries) rethrow;
          debugPrint('Retry attempt $attempts for $path');
          await Future.delayed(Duration(milliseconds: attempts * 500));
        }
      }
      throw Exception('Max retries exceeded');
    }

    final future = request();
    _pendingRequests[cacheKey] = future;

    try {
      return await future;
    } finally {
      _removePendingRequest(cacheKey);
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    int maxRetries = 0,
  }) async {
    int attempts = 0;
    while (attempts <= maxRetries) {
      try {
        return await _dio.put(path, data: data, queryParameters: queryParameters);
      } catch (e) {
        attempts++;
        if (attempts > maxRetries) rethrow;
        debugPrint('Retry attempt $attempts for $path');
        await Future.delayed(Duration(milliseconds: attempts * 500));
      }
    }
    throw Exception('Max retries exceeded');
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    int maxRetries = 0,
  }) async {
    int attempts = 0;
    while (attempts <= maxRetries) {
      try {
        return await _dio.delete(path, data: data, queryParameters: queryParameters);
      } catch (e) {
        attempts++;
        if (attempts > maxRetries) rethrow;
        debugPrint('Retry attempt $attempts for $path');
        await Future.delayed(Duration(milliseconds: attempts * 500));
      }
    }
    throw Exception('Max retries exceeded');
  }

  void cancelPendingRequests(String pathPattern) {
    _cancelTokens.forEach((key, token) {
      if (key.contains(pathPattern)) {
        token.cancel('Cancelled by user');
      }
    });
  }

  void clearCache() {
    _cache.clear();
    debugPrint('Cache cleared');
  }

  void clearCacheForPath(String path) {
    _cache.removeWhere((key, value) => key.contains(path));
    debugPrint('Cache cleared for $path');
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
    clearCache();
  }

  Future<Response> createBackup() async {
    return _dio.post('/api/v1/backup');
  }

  Future<Response> getBackupList({int page = 1, int pageSize = 10}) async {
    return _dio.get('/api/v1/backup', queryParameters: {
      'page': page,
      'pageSize': pageSize,
    });
  }

  Future<Response> restoreBackup(int backupId) async {
    return _dio.post('/api/v1/backup/restore/$backupId');
  }

  Future<Response> deleteBackup(int backupId) async {
    return _dio.delete('/api/v1/backup/$backupId');
  }

  AppError parseError(dynamic error) {
    return AppError.fromDioError(error);
  }
}