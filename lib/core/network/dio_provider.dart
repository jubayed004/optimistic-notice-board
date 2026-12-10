import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../debug/debug_switches.dart';
import 'mock/mock_notice_interceptor.dart';
import 'mock/mock_server.dart';

part 'dio_provider.g.dart';

/// The app's HTTP client. Every call is answered by [MockNoticeInterceptor]; the base URL is a
/// made-up address that is never reached.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.notice101.invalid'));
  dio.interceptors.add(
    MockNoticeInterceptor(
      server: ref.watch(mockServerProvider),
      switches: ref.watch(debugSwitchesProvider),
      isOnline: _isOnline,
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}

Future<bool> _isOnline() async {
  final results = await Connectivity().checkConnectivity();
  return results.any((result) => result != ConnectivityResult.none);
}
