import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  bool _isConnected = true;
  ConnectivityResult _connectivityResult = ConnectivityResult.wifi;

  bool get isConnected => _isConnected;
  ConnectivityResult get connectivityResult => _connectivityResult;

  String get connectionType {
    switch (_connectivityResult) {
      case ConnectivityResult.wifi:
        return 'Wi-Fi';
      case ConnectivityResult.mobile:
        return '移动网络';
      case ConnectivityResult.ethernet:
        return '以太网';
      case ConnectivityResult.bluetooth:
        return '蓝牙';
      case ConnectivityResult.vpn:
        return 'VPN';
      case ConnectivityResult.other:
        return '其他网络';
      case ConnectivityResult.none:
      default:
        return '无网络';
    }
  }

  NetworkService() {
    _initConnectivity();
    _connectivity.onConnectivityChanged.listen(_handleConnectivityResults);
  }

  Future<void> _initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _handleConnectivityResults(results);
    } catch (e) {
      debugPrint('网络状态检测失败: $e');
      _isConnected = false;
    }
  }

  void _handleConnectivityResults(List<ConnectivityResult> results) {
    if (results.isEmpty) {
      _connectivityResult = ConnectivityResult.none;
    } else {
      _connectivityResult = results.contains(ConnectivityResult.mobile)
          ? ConnectivityResult.mobile
          : results.contains(ConnectivityResult.wifi)
              ? ConnectivityResult.wifi
              : results.contains(ConnectivityResult.ethernet)
                  ? ConnectivityResult.ethernet
                  : results.first;
    }
    _isConnected = !results.contains(ConnectivityResult.none);
    notifyListeners();
  }

  Future<bool> checkConnection() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _handleConnectivityResults(results);
      return _isConnected;
    } catch (e) {
      return false;
    }
  }
}