import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'mock_notice_server.dart';

/// Plugs [MockNoticeServer] into Dio, so the app uses a normal Dio client and
/// switching to a real backend later is a one-line change of adapter/baseUrl.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter(this._server);

  final MockNoticeServer _server;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    try {
      final response = await _server.handle(options.method, options.uri);
      return ResponseBody.fromString(
        jsonEncode(response.body),
        response.statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    } on MockOfflineException {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline',
      );
    }
  }

  @override
  void close({bool force = false}) {}
}
