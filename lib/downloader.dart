import 'dart:io';

class DownloadResult {
  DownloadResult(this.bytes, this.resumedFrom);
  final List<int> bytes;
  final int resumedFrom;
}

class RateLimited implements Exception {
  RateLimited(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Minimal resumable downloader prototype for stage-0 validation.
Future<DownloadResult> downloadResumable(Uri url, {List<int> existing = const []}) async {
  final client = HttpClient();
  try {
    final req = await client.getUrl(url);
    if (existing.isNotEmpty) {
      req.headers.set(HttpHeaders.rangeHeader, 'bytes=${existing.length}-');
    }
    final res = await req.close();
    if (res.statusCode == 429) {
      await res.drain<void>();
      throw RateLimited('下载太频繁，请稍后再试');
    }
    if (res.statusCode != 200 && res.statusCode != 206) {
      await res.drain<void>();
      throw HttpException('HTTP ${res.statusCode}', uri: url);
    }
    final body = <int>[];
    await for (final chunk in res) {
      body.addAll(chunk);
    }
    if (res.statusCode == 206) {
      return DownloadResult([...existing, ...body], existing.length);
    }
    return DownloadResult(body, 0);
  } finally {
    client.close();
  }
}
