import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:linverse_flutter_spike/downloader.dart';

void main() {
  late HttpServer server;
  final payload = List<int>.generate(100000, (i) => i % 251);

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (req.uri.path == '/limited') {
        req.response.statusCode = 429;
        req.response.write('too many');
        await req.response.close();
        return;
      }
      final range = req.headers.value(HttpHeaders.rangeHeader);
      if (range != null) {
        final start = int.parse(range.replaceAll(RegExp(r'[^0-9]'), ''));
        req.response.statusCode = 206;
        req.response.headers.set(HttpHeaders.contentRangeHeader,
            'bytes $start-${payload.length - 1}/${payload.length}');
        req.response.add(payload.sublist(start));
      } else {
        req.response.add(payload);
      }
      await req.response.close();
    });
  });
  tearDown(() => server.close(force: true));

  Uri url(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');

  test('full download integrity', () async {
    final r = await downloadResumable(url('/file'));
    expect(r.bytes, payload);
    expect(r.resumedFrom, 0);
  });

  test('resume with Range', () async {
    final partial = payload.sublist(0, 40000);
    final r = await downloadResumable(url('/file'), existing: partial);
    expect(r.bytes, payload);
    expect(r.resumedFrom, 40000);
  });

  test('429 gives friendly error', () async {
    expect(() => downloadResumable(url('/limited')), throwsA(isA<RateLimited>()));
  });
}
