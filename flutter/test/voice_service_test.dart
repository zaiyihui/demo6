import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/services/voice_service.dart';

void main() {
  group('VoiceService Tests', () {
    test('VoiceService is a singleton', () {
      final instance1 = VoiceService();
      final instance2 = VoiceService();

      expect(identical(instance1, instance2), isTrue);
    });

    test('isListening returns false initially', () {
      final service = VoiceService();

      expect(service.isListening, isFalse);
    });
  });
}