import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the mock data against the brief: 12 notices, English and Bangla, all three categories.
void main() {
  final notices =
      ((jsonDecode(File('assets/mock/notices.json').readAsStringSync())
                  as Map<String, dynamic>)['notices']
              as List<dynamic>)
          .cast<Map<String, dynamic>>();

  test('has 12 notices with unique ids', () {
    expect(notices, hasLength(12));
    expect(notices.map((notice) => notice['id']).toSet(), hasLength(12));
  });

  test('every notice has its text in English and Bangla', () {
    for (final notice in notices) {
      for (final key in ['title_en', 'title_bn', 'body_en', 'body_bn']) {
        expect(
          notice[key],
          isA<String>().having((s) => s.trim(), 'text', isNotEmpty),
        );
      }
    }
  });

  test('uses all three categories, and has read and unread notices', () {
    expect(notices.map((notice) => notice['category']).toSet(), {
      'exams',
      'classes',
      'general',
    });
    expect(notices.map((notice) => notice['is_read']).toSet(), {true, false});
  });
}
