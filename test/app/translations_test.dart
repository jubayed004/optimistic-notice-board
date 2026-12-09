import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Flattens nested JSON into dotted keys: {"app": {"title": …}} → "app.title".
Map<String, String> _flatten(Map<String, dynamic> json, [String prefix = '']) {
  final out = <String, String>{};
  json.forEach((key, value) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    if (value is Map<String, dynamic>) {
      out.addAll(_flatten(value, path));
    } else {
      out[path] = value as String;
    }
  });
  return out;
}

Map<String, String> _load(String lang) => _flatten(
  jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  final en = _load('en');
  final bn = _load('bn');

  test('en.json and bn.json have exactly the same keys', () {
    expect(
      bn.keys.toSet().difference(en.keys.toSet()),
      isEmpty,
      reason: 'keys only in bn.json',
    );
    expect(
      en.keys.toSet().difference(bn.keys.toSet()),
      isEmpty,
      reason: 'keys only in en.json',
    );
  });

  test('no translation is empty', () {
    for (final entry in [...en.entries, ...bn.entries]) {
      expect(entry.value.trim(), isNotEmpty, reason: entry.key);
    }
  });

  test('a text with a {} placeholder has it in both languages', () {
    for (final key in en.keys) {
      expect(
        '{}'.allMatches(bn[key]!).length,
        '{}'.allMatches(en[key]!).length,
        reason: key,
      );
    }
  });
}
