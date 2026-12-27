import 'dart:convert';
import 'dart:io';

import 'package:flutter_math_fork/flutter_math.dart'
    show ParseException, TexParserSettings;
import 'package:flutter_math_fork/src/parser/tex/parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linverse_flutter_spike/spike_data.dart';

void main() {
  test('report formula parsing by category', () {
    final source = File(sampleAsset).readAsStringSync();
    final root = jsonDecode(source) as Map<String, dynamic>;
    final samples = (root['samples'] as List).cast<Map<String, dynamic>>();
    expect(samples, hasLength(200));

    final totals = <String, int>{};
    final failures = <String, List<String>>{};
    final failedIds = <String>[];
    for (final sample in samples) {
      final category = sample['category'] as String;
      final id = sample['id'] as String;
      totals[category] = (totals[category] ?? 0) + 1;
      try {
        TexParser(sample['latex'] as String, const TexParserSettings()).parse();
      } on ParseException catch (error) {
        (failures[category] ??= []).add('$id: ${error.message}');
        failedIds.add(id);
      }
    }

    for (final entry in totals.entries) {
      final reasons = failures[entry.key] ?? const <String>[];
      final count = reasons.length;
      print('${entry.key}: 成功 ${entry.value - count}，失败 $count');
      for (final reason in reasons.take(3)) {
        print('  $reason');
      }
    }
    print('总计 ${samples.length}：成功 ${samples.length - failedIds.length}，'
        '失败 ${failedIds.length}');
    print('失败 ID：$failedIds');
  });
}
