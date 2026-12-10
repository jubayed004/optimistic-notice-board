import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Runs on the computer while the app runs on the simulator; saves each screenshot the test
/// takes to `docs/screenshots/NAME.png`.
Future<void> main() {
  return integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File('docs/screenshots/$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}
