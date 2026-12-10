import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The brief: no hard-coded user text. Every string a user sees comes from en.json / bn.json, so
/// a quoted string passed straight to a widget that shows text is a mistake.
void main() {
  test('no widget in lib/ shows a string literal', () {
    // Text('…'), tooltip: '…', label: '…', semanticsLabel: '…', title: '…', and the same with ".
    final literal = RegExp(
      r'''(\bText\(|\b(tooltip|label|semanticsLabel|title|hintText|labelText):)\s*['"]''',
    );

    final found = [
      for (final file in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') &&
            !file.path.endsWith('.g.dart') &&
            !file.path.endsWith('.freezed.dart'))
          for (final (index, line) in file.readAsLinesSync().indexed)
            if (literal.hasMatch(line))
              '${file.path}:${index + 1}: ${line.trim()}',
    ];

    expect(found, isEmpty);
  });
}
