import 'dart:convert';

import 'package:dio/dio.dart';

import '../../debug/debug_switches.dart';
import 'mock_server.dart';

/// Answers the notice API inside the app, so no request ever leaves the phone.
///
/// Everything above it (data source, repository, controller) is the same code it would be for a
/// real server: remove this interceptor, set a real base URL, and nothing else changes.
///
/// | Call                         | Answer                          |
/// |------------------------------|---------------------------------|
/// | `GET /notices`               | `200 { server_time, notices }`  |
/// | `GET /notices?filter=unread` | same, only `is_read: false`     |
/// | `POST /notices/{id}/read`    | `200 { id, is_read: true }`     |
/// | `POST /notices/read-all`     | `200 { updated }`               |
/// | `POST /notices/{id}/unread`  | `200 { id, is_read: false }`    |
///
/// The last one is not in the brief's API; the swipe bonus needs a way back to unread.
class MockNoticeInterceptor extends Interceptor {
  MockNoticeInterceptor({
    required this._server,
    required this._switches,
    required this._isOnline,
  });

  final MockServer _server;
  final DebugSwitches _switches;
  final Future<bool> Function() _isOnline;

  static final _markPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    await Future<void>.delayed(_switches.delay);

    // A real check, so turning the internet off shows the error state, and Retry works once
    // it is back.
    if (!await _isOnline()) {
      return handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'No internet connection',
        ),
      );
    }

    final path = options.uri.path;
    final isLoad = options.method == 'GET' && path == '/notices';
    final isSave = options.method == 'POST' && path.startsWith('/notices/');

    if ((isLoad && _switches.takeFailNextLoad()) ||
        (isSave && _switches.takeFailNextSave())) {
      return handler.reject(_error(options, 500));
    }

    final Map<String, dynamic>? body;
    if (isLoad) {
      body = _switches.emptyResponse
          ? _server.emptyList()
          : await _server.list(
              unreadOnly: options.uri.queryParameters['filter'] == 'unread',
            );
      // To see the empty state without the debug switch, comment out the `body = …` above and
      // use this line instead:
      // body = _server.emptyList();
    } else if (isSave && path == '/notices/read-all') {
      body = await _server.markAllRead();
    } else if (_markPath.firstMatch(path) case final match? when isSave) {
      final id = match.group(1)!;
      body = match.group(2) == 'read'
          ? await _server.markRead(id)
          : await _server.markUnread(id);
    } else {
      body = null;
    }

    if (body == null) return handler.reject(_error(options, 404));

    // Encode and decode, as the network would: the caller gets its own copy, never the
    // server's live maps.
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: jsonDecode(jsonEncode(body)),
      ),
    );
  }

  DioException _error(RequestOptions options, int statusCode) {
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: statusCode),
    );
  }
}
