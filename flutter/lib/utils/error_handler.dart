import 'package:flutter/material.dart';

enum ErrorType {
  network,
  business,
  form,
  auth,
  server,
  validation,
  timeout,
  cancelled,
  unknown,
}

class AppError {
  final ErrorType type;
  final String message;
  final int? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppError({
    required this.type,
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  factory AppError.fromType(ErrorType type, {String? message}) {
    String defaultMessage;
    switch (type) {
      case ErrorType.network:
        defaultMessage = '网络连接异常，请检查网络设置';
        break;
      case ErrorType.business:
        defaultMessage = '操作失败，请稍后重试';
        break;
      case ErrorType.form:
        defaultMessage = '请填写完整信息';
        break;
      case ErrorType.auth:
        defaultMessage = '登录状态已过期，请重新登录';
        break;
      case ErrorType.server:
        defaultMessage = '服务器繁忙，请稍后重试';
        break;
      case ErrorType.validation:
        defaultMessage = '数据校验失败，请检查输入';
        break;
      case ErrorType.timeout:
        defaultMessage = '请求超时，请检查网络';
        break;
      case ErrorType.cancelled:
        defaultMessage = '请求已取消';
        break;
      case ErrorType.unknown:
        defaultMessage = '未知错误，请联系客服';
    }
    return AppError(
      type: type,
      message: message ?? defaultMessage,
    );
  }

  factory AppError.fromDioError(dynamic error) {
    final stackTrace = StackTrace.current;
    
    if (error.response != null) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      String? message;

      if (data is Map) {
        message = data['message']?.toString();
      } else if (data is String) {
        message = data;
      }

      switch (statusCode) {
        case 400:
          return AppError.fromType(ErrorType.validation, message: message);
        case 401:
          return AppError.fromType(ErrorType.auth, message: message);
        case 403:
          return AppError.fromType(ErrorType.auth, message: message ?? '权限不足');
        case 404:
          return AppError.fromType(ErrorType.business, message: message ?? '资源不存在');
        case 409:
          return AppError.fromType(ErrorType.business, message: message ?? '资源冲突');
        case 422:
          return AppError.fromType(ErrorType.validation, message: message);
        case 429:
          return AppError.fromType(ErrorType.server, message: message ?? '请求过于频繁，请稍后重试');
        case 500:
        case 502:
        case 503:
        case 504:
          return AppError.fromType(ErrorType.server, message: message);
        default:
          return AppError.fromType(ErrorType.business, message: message);
      }
    } else {
      final errorTypeStr = error.type?.toString() ?? '';
      
      if (errorTypeStr.contains('Cancel')) {
        return AppError.fromType(ErrorType.cancelled);
      }
      if (errorTypeStr.contains('Timeout') || errorTypeStr.contains('timeout')) {
        return AppError.fromType(ErrorType.timeout);
      }
      if (errorTypeStr.contains('Connection') || 
          errorTypeStr.contains('connect') ||
          errorTypeStr.contains('Socket')) {
        return AppError.fromType(ErrorType.network);
      }
      if (errorTypeStr.contains('BadCertificate')) {
        return AppError.fromType(ErrorType.network, message: 'SSL证书验证失败');
      }
      
      return AppError(
        type: ErrorType.unknown,
        message: error.toString(),
        originalError: error,
        stackTrace: stackTrace,
      );
    }
  }

  factory AppError.fromException(dynamic exception, {String? message}) {
    final stackTrace = StackTrace.current;
    
    if (exception is AppError) {
      return exception;
    }
    
    if (exception is FormatException) {
      return AppError(
        type: ErrorType.validation,
        message: message ?? '数据格式错误: ${exception.message}',
        originalError: exception,
        stackTrace: stackTrace,
      );
    }
    
    if (exception is RangeError) {
      return AppError(
        type: ErrorType.validation,
        message: message ?? '数据范围错误',
        originalError: exception,
        stackTrace: stackTrace,
      );
    }
    
    if (exception is ArgumentError) {
      return AppError(
        type: ErrorType.validation,
        message: message ?? '参数错误: ${exception.message}',
        originalError: exception,
        stackTrace: stackTrace,
      );
    }
    
    return AppError(
      type: ErrorType.unknown,
      message: message ?? exception.toString(),
      originalError: exception,
      stackTrace: stackTrace,
    );
  }

  Color get backgroundColor {
    switch (type) {
      case ErrorType.network:
        return const Color(0xFFE3F2FD);
      case ErrorType.business:
        return const Color(0xFFFFEBEE);
      case ErrorType.form:
      case ErrorType.validation:
        return const Color(0xFFFFF3E0);
      case ErrorType.auth:
        return const Color(0xFFFCE4EC);
      case ErrorType.server:
        return const Color(0xFFE8EAF6);
      case ErrorType.timeout:
        return const Color(0xFFF3E5F5);
      case ErrorType.cancelled:
        return const Color(0xFFF5F5F5);
      case ErrorType.unknown:
        return const Color(0xFFF5F5F5);
    }
  }

  Color get textColor {
    switch (type) {
      case ErrorType.network:
        return const Color(0xFF1976D2);
      case ErrorType.business:
        return const Color(0xFFC62828);
      case ErrorType.form:
      case ErrorType.validation:
        return const Color(0xFFE65100);
      case ErrorType.auth:
        return const Color(0xFFC2185B);
      case ErrorType.server:
        return const Color(0xFF3F51B5);
      case ErrorType.timeout:
        return const Color(0xFF7B1FA2);
      case ErrorType.cancelled:
        return const Color(0xFF757575);
      case ErrorType.unknown:
        return const Color(0xFF424242);
    }
  }

  IconData get icon {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.business:
        return Icons.error_outline;
      case ErrorType.form:
      case ErrorType.validation:
        return Icons.edit_note;
      case ErrorType.auth:
        return Icons.lock_outline;
      case ErrorType.server:
        return Icons.cloud_off;
      case ErrorType.timeout:
        return Icons.timer_off;
      case ErrorType.cancelled:
        return Icons.cancel;
      case ErrorType.unknown:
        return Icons.help_outline;
    }
  }

  void log() {
    debugPrint('=== AppError Log ===');
    debugPrint('Type: $type');
    debugPrint('Message: $message');
    debugPrint('Code: $code');
    if (originalError != null) {
      debugPrint('Original Error: $originalError');
    }
    if (stackTrace != null) {
      debugPrint('Stack Trace: $stackTrace');
    }
    debugPrint('====================');
  }
}

void showErrorToast(BuildContext context, AppError error) {
  if (error.type == ErrorType.cancelled) {
    return;
  }
  
  error.log();
  
  final isElderMode = MediaQuery.of(context).size.width < 600;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: error.backgroundColor,
      content: Row(
        children: [
          Icon(error.icon, color: error.textColor, size: isElderMode ? 24 : 20),
          SizedBox(width: isElderMode ? 12 : 8),
          Expanded(
            child: Text(
              error.message,
              style: TextStyle(
                color: error.textColor,
                fontSize: isElderMode ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(
        left: isElderMode ? 16 : 32,
        right: isElderMode ? 16 : 32,
        bottom: MediaQuery.of(context).padding.bottom + (isElderMode ? 16 : 8),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      elevation: 4,
      duration: const Duration(seconds: 3),
      action: error.type == ErrorType.auth 
          ? SnackBarAction(
              label: '重新登录',
              textColor: error.textColor,
              onPressed: () {
                Navigator.of(context).pushReplacementNamed('/login');
              },
            )
          : null,
    ),
  );
}

void showSuccessToast(BuildContext context, String message) {
  final isElderMode = MediaQuery.of(context).size.width < 600;
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: const Color(0xFFE8F5E9),
      content: Row(
        children: [
          Icon(Icons.check_circle, color: const Color(0xFF2E7D32), size: isElderMode ? 24 : 20),
          SizedBox(width: isElderMode ? 12 : 8),
          Text(
            message,
            style: TextStyle(
              color: const Color(0xFF2E7D32),
              fontSize: isElderMode ? 16 : 14,
            ),
          ),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(
        left: isElderMode ? 16 : 32,
        right: isElderMode ? 16 : 32,
        bottom: MediaQuery.of(context).padding.bottom + (isElderMode ? 16 : 8),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isElderMode ? 16 : 12),
      ),
      elevation: 4,
      duration: const Duration(seconds: 2),
    ),
  );
}

void handleApiError(BuildContext context, dynamic error) {
  final dynamic e = error;
  final appError = error is AppError 
      ? error 
      : (e.response != null ? AppError.fromDioError(e) : AppError.fromException(error));
  showErrorToast(context, appError);
}

Future<T?> safeApiCall<T>(
  Future<T> Function() apiCall, {
  required BuildContext context,
  String? errorMessage,
}) async {
  try {
    return await apiCall();
  } catch (error) {
    final dynamic e = error;
    final appError = error is AppError
        ? error
        : (e.response != null ? AppError.fromDioError(e) : AppError.fromException(error, message: errorMessage));
    showErrorToast(context, appError);
    return null;
  }
}

class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(dynamic error)? fallback;

  const ErrorBoundary({super.key, required this.child, this.fallback});

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  dynamic _error;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      final appError = AppError.fromException(_error);
      appError.log();
      
      return widget.fallback?.call(_error) ?? _buildErrorView(appError);
    }
    
    return ErrorWidgetBuilder(
      child: widget.child,
      onError: (error) {
        setState(() => _error = error);
      },
    );
  }
  
  Widget _buildErrorView(AppError error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(error.icon, size: 64, color: error.textColor),
            const SizedBox(height: 16),
            Text(
              error.message,
              style: TextStyle(fontSize: 16, color: error.textColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _error = null);
              },
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorWidgetBuilder extends StatelessWidget {
  final Widget child;
  final void Function(dynamic error) onError;

  const ErrorWidgetBuilder({super.key, required this.child, required this.onError});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
