import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app_locales.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('boots to the Notices screen in English', (tester) async {
    await pumpApp(tester);

    expect(find.text('Notices'), findsOneWidget);
  });

  testWidgets('boots in Bangla when the language is Bangla', (tester) async {
    await pumpApp(tester, locale: AppLocales.bn);

    expect(find.text('নোটিশ'), findsOneWidget);
  });

  testWidgets('the language button switches English ↔ Bangla', (tester) async {
    await pumpApp(tester);

    await tapAndSettle(tester, find.byIcon(Icons.translate));
    expect(find.text('নোটিশ'), findsOneWidget);

    await tapAndSettle(tester, find.byIcon(Icons.translate));
    expect(find.text('Notices'), findsOneWidget);
  });

  testWidgets('the theme button switches light ↔ dark', (tester) async {
    await pumpApp(tester);
    Brightness shown() =>
        Theme.of(tester.element(find.text('Notices'))).brightness;

    expect(shown(), Brightness.light); // the test phone is in light mode

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.light);
  });
}
