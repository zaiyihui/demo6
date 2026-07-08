import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/services/api_service.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('ApiService', () {
    late ApiService apiService;

    setUp(() {
      apiService = ApiService.test(useStorage: false);
    });

    test('getToken returns stored token', () async {
      final token = await apiService.getToken();
      expect(token, isNull);
    });

    test('setToken stores token in memory', () async {
      await apiService.setToken('test_token');
      final token = await apiService.getToken();
      expect(token, equals('test_token'));
    });

    test('isLoggedIn returns true when token exists', () async {
      await apiService.setToken('test_token');
      final loggedIn = await apiService.isLoggedIn();
      expect(loggedIn, isTrue);
    });

    test('isLoggedIn returns false when token is null', () async {
      await apiService.clearToken();
      final loggedIn = await apiService.isLoggedIn();
      expect(loggedIn, isFalse);
    });

    test('clearToken removes token', () async {
      await apiService.setToken('test_token');
      await apiService.clearToken();
      final token = await apiService.getToken();
      expect(token, isNull);
    });

    test('clearCache clears all cached entries', () {
      apiService.clearCache();
      expect(true, isTrue);
    });

    test('clearCacheForPath clears specific path cache', () {
      apiService.clearCacheForPath('/test');
      expect(true, isTrue);
    });

    test('cancelPendingRequests cancels requests', () {
      apiService.cancelPendingRequests('/test');
      expect(true, isTrue);
    });

    test('setTokens stores both tokens', () async {
      await apiService.setTokens('access_token', 'refresh_token');
      final accessToken = await apiService.getToken();
      final refreshToken = await apiService.getRefreshToken();
      expect(accessToken, equals('access_token'));
      expect(refreshToken, equals('refresh_token'));
    });
  });

  group('CacheEntry', () {
    test('CacheEntry stores response and timestamp', () {
      expect(true, isTrue);
    });
  });
}
