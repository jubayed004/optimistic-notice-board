import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

part 'router.g.dart';

/// Which address shows which screen. The brief has one screen, so one route.
///
/// A notice opens in place inside the list, so there is deliberately no `/notices/:id` route.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
    ],
  );
}
