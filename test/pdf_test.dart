import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  test('pdfrx opens three sample tiers', () async {
    final home = Platform.environment['HOME']!;
    final samples = <String, String>{
      'small': '$home/workspace/linverse/textbook-screening/elective-20261208/pdfs/语文选择性必修下册.pdf',
      'medium': '$home/workspace/linverse/backend/scripts/textbook-ingest/pdfs/英语必修三.pdf',
      'largest': '$home/workspace/linverse/textbook-screening/elective-20261208/pdfs/生物学选择性必修3.pdf',
    };
    for (final entry in samples.entries) {
      final file = File(entry.value);
      expect(file.existsSync(), isTrue, reason: entry.value);
      final sw = Stopwatch()..start();
      final doc = await PdfDocument.openFile(entry.value);
      final openMs = sw.elapsedMilliseconds;
      final pages = doc.pages.length;
      sw.reset();
      final img = await doc.pages[pages ~/ 2].render(width: 800, height: 1131);
      final renderMs = sw.elapsedMilliseconds;
      print('${entry.key}: bytes=${file.lengthSync()} pages=$pages openMs=$openMs '
          'renderMidMs=$renderMs img=${img?.width}x${img?.height} '
          'rssMB=${ProcessInfo.currentRss ~/ 1048576}');
      expect(pages, greaterThan(100));
      expect(img, isNotNull);
      await doc.dispose();
    }
  }, skip: Platform.environment['PDF_TEST'] != '1', timeout: const Timeout(Duration(minutes: 5)));
}
