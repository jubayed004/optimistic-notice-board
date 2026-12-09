import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/main.dart';

void main() {
  testWidgets('the app boots to a screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NoticeApp()));

    expect(find.byType(Scaffold), findsOneWidget);
  });
}
