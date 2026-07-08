import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/services/ai_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('AIConfig Tests', () {
    test('AIConfig fromJson creates valid object', () {
      final json = {
        'apiEndpoint': 'https://api.example.com/v1',
        'apiKey': 'test-key',
        'modelName': 'gpt-4',
        'systemPrompt': 'Test prompt',
      };

      final config = AIConfig.fromJson(json);

      expect(config.apiEndpoint, 'https://api.example.com/v1');
      expect(config.apiKey, 'test-key');
      expect(config.modelName, 'gpt-4');
      expect(config.systemPrompt, 'Test prompt');
    });

    test('AIConfig isValid returns true for valid config', () {
      const config = AIConfig(
        apiEndpoint: 'https://api.example.com/v1',
        apiKey: 'test-key',
        modelName: 'gpt-4',
        systemPrompt: '',
      );

      expect(config.isValid, isTrue);
    });

    test('AIConfig isValid returns false for missing endpoint', () {
      const config = AIConfig(
        apiEndpoint: '',
        apiKey: 'test-key',
        modelName: 'gpt-4',
        systemPrompt: '',
      );

      expect(config.isValid, isFalse);
    });

    test('AIConfig isValid returns false for missing apiKey', () {
      const config = AIConfig(
        apiEndpoint: 'https://api.example.com/v1',
        apiKey: '',
        modelName: 'gpt-4',
        systemPrompt: '',
      );

      expect(config.isValid, isFalse);
    });

    test('AIConfig toJson serializes correctly', () {
      const config = AIConfig(
        apiEndpoint: 'https://api.example.com/v1',
        apiKey: 'test-key',
        modelName: 'gpt-4',
        systemPrompt: 'Test prompt',
      );

      final json = config.toJson();

      expect(json['apiEndpoint'], 'https://api.example.com/v1');
      expect(json['apiKey'], 'test-key');
      expect(json['modelName'], 'gpt-4');
      expect(json['systemPrompt'], 'Test prompt');
    });
  });

  group('AIService Tests', () {
    setUp(() {
      AIService.setStorage(MemoryAIStorage());
    });

    test('hasConfig returns false when no config set', () {
      expect(AIService.hasConfig, isFalse);
    });

    test('hasConfig returns true when valid config set', () async {
      await AIService.setConfig(const AIConfig(
        apiEndpoint: 'https://api.example.com/v1',
        apiKey: 'test-key',
        modelName: 'gpt-4',
        systemPrompt: '',
      ));

      expect(AIService.hasConfig, isTrue);
    });

    test('effectiveSystemPrompt returns default when no config', () {
      expect(AIService.effectiveSystemPrompt, isNotEmpty);
    });

    test('effectiveSystemPrompt returns custom prompt when configured', () async {
      const customPrompt = 'Custom system prompt';
      await AIService.setConfig(const AIConfig(
        apiEndpoint: 'https://api.example.com/v1',
        apiKey: 'test-key',
        modelName: 'gpt-4',
        systemPrompt: customPrompt,
      ));

      expect(AIService.effectiveSystemPrompt, customPrompt);
    });

    test('analyzeComplications returns null when no config', () async {
      final result = await AIService.analyzeComplications(
        userDescription: 'test',
        uploadedFileNames: [],
      );

      expect(result, isNull);
    });

    test('chatCompletion returns null when no config', () async {
      final result = await AIService.chatCompletion('test');
      expect(result, isNull);
    });
  });
}
