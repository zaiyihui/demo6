import 'package:flutter_test/flutter_test.dart';
import 'package:rehabilitation_assistant/services/taboo_service.dart';
import 'package:flutter/material.dart';

void main() {
  group('TabooService Tests', () {
    test('getDefaultTabooResult returns valid result', () {
      final result = TabooService.getDefaultTabooResult();

      expect(result, isNotNull);
      expect(result.categories, isNotEmpty);
      expect(result.isDynamic, isFalse);
      expect(result.source, '通用健康建议');
    });

    test('getAllDefaultCategories returns all categories', () {
      final categories = TabooService.getAllDefaultCategories();

      expect(categories, isNotEmpty);
      expect(categories.length, greaterThan(0));
    });

    test('getItemsForCategory returns items for valid category', () {
      final items = TabooService.getItemsForCategory('辛辣刺激');

      expect(items, isNotEmpty);
      expect(items.contains('辣椒'), isTrue);
    });

    test('getItemsForCategory returns empty for invalid category', () {
      final items = TabooService.getItemsForCategory('不存在的类别');

      expect(items, isEmpty);
    });

    test('TabooCategory has correct properties', () {
      final category = TabooCategory(
        name: 'Test Category',
        icon: '🍎',
        description: 'Test description',
        color: const Color(0xFF00FF00),
      );

      expect(category.name, 'Test Category');
      expect(category.icon, '🍎');
      expect(category.description, 'Test description');
      expect(category.color, const Color(0xFF00FF00));
    });

    test('TabooResult has correct structure', () {
      final result = TabooResult(
        isDynamic: true,
        categories: [],
        specificItems: ['禁忌1', '禁忌2'],
        exerciseLimits: ['运动限制'],
        advices: [],
        source: '测试来源',
      );

      expect(result.specificItems.length, 2);
      expect(result.exerciseLimits.length, 1);
      expect(result.isDynamic, isTrue);
      expect(result.source, '测试来源');
    });
  });
}