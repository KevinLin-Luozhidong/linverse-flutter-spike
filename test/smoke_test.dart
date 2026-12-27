import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linverse_flutter_spike/main.dart';
import 'package:linverse_flutter_spike/spike_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled JSON contains 200 distinct nonempty samples', () async {
    final samples = parseSamples(await rootBundle.loadString(sampleAsset));
    expect(samples, hasLength(200));
    expect(samples.map((sample) => sample.id).toSet(), hasLength(200));
    for (final sample in samples) {
      expect(sample.id.trim(), isNotEmpty);
      expect(sample.latex.trim(), isNotEmpty);
    }
  });

  test('compression estimate respects the strict decimal limit', () {
    expect(() => estimateCompression(0), throwsArgumentError);
    expect(estimateCompression(3999999), (scale: 1.0, bytes: 3999999));
    for (final bytes in [4000000, 10000000, 50000000]) {
      final result = estimateCompression(bytes);
      expect(result.scale, inExclusiveRange(0, 1));
      expect(result.bytes, inExclusiveRange(0, 4000000));
    }
    expect(estimateCompression(10000000).scale, closeTo(0.6, 1e-9));
  });

  test('offline lookup trims input and handles misses', () {
    expect(lookup(' 加速度 '), contains('m/s²'));
    expect(lookup('未知'), isNull);
  });

  test('stream preserves each prefix including incomplete TeX', () async {
    final stream = streamPrefixes(['解：', r'\frac{', '1}{2}'], Duration.zero);
    expect(await stream.toList(), ['解：', r'解：\frac{', r'解：\frac{1}{2}']);
  });

  testWidgets('V6 keeps lookup available offline', (tester) async {
    await tester.pumpWidget(const SpikeApp());
    await tester.tap(find.text('V6 流式回答与离线词典'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('模拟断网'));
    await tester.pumpAndSettle();
    expect(find.textContaining('网络已断开'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '惯性');
    await tester.pump();
    expect(find.textContaining('保持原有运动状态'), findsOneWidget);
  });
}
