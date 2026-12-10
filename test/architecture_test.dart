import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the layer rule from the brief: screens never import the data layer, and the domain
/// stays plain Dart (no HTTP, no storage, no data layer).
void main() {
  Iterable<(String, String)> importsIn(String layer) sync* {
    for (final feature in Directory(
      'lib/features',
    ).listSync().whereType<Directory>()) {
      final dir = Directory('${feature.path}/$layer');
      if (!dir.existsSync()) continue;
      for (final file in dir.listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        for (final line in file.readAsLinesSync()) {
          if (line.startsWith('import ')) yield (file.path, line);
        }
      }
    }
  }

  test('presentation never imports the data layer', () {
    final bad = [
      for (final (path, line) in importsIn('presentation'))
        if (line.contains('/data/')) '$path: $line',
    ];
    expect(bad, isEmpty);
  });

  test('domain imports no data layer, HTTP or storage', () {
    final bad = [
      for (final (path, line) in importsIn('domain'))
        if (line.contains('/data/') ||
            line.contains('package:dio') ||
            line.contains('package:shared_preferences'))
          '$path: $line',
    ];
    expect(bad, isEmpty);
  });
}
