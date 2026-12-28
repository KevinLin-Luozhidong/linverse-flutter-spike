import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:linverse_flutter_spike/formula_native.dart';
import 'package:linverse_flutter_spike/spike_data.dart';
import 'package:ratex_flutter/ratex_flutter.dart';

void main() {
  test('RaTeX native layout report', () {
    final engine = RaTeXEngine.instance;
    final rows = jsonDecode(File(sampleAsset).readAsStringSync())['samples'] as List;
    expect(rows, hasLength(200));
    for (final input in [r'\ce{H2O}', r'\pu{2 m}', r'\unit{m}', r'\vect{v}', r'\unknown{x}']) {
      try {
        final glyphs = engine.parseAndLayout(input).items.whereType<GlyphPathItem>();
        print('$input glyphs=${String.fromCharCodes(glyphs.map((item) => item.charCode))}');
      } on RaTeXException catch (error) {
        print('$input $error');
      }
    }
    for (final expand in [false, true]) {
      var passed = 0;
      for (final category in rows.map((row) => row['category']).toSet()) {
        final group = rows.where((row) => row['category'] == category);
        final failures = <String>[];
        for (final row in group) {
          final source = row['latex'] as String;
          try {
            final layout = engine.parseAndLayout(expand ? expandPhysics(source) : source);
            if (layout.items.isEmpty || !(layout.width > 0)) {
              throw const RaTeXException('empty layout');
            }
            passed++;
          } on RaTeXException catch (error) {
            if (failures.isEmpty) print('$category $error');
            failures.add(row['id'] as String);
          }
        }
        print('expand=$expand $category ${group.length - failures.length}/${group.length} failed=$failures');
      }
      print('expand=$expand success=$passed failed=${rows.length - passed}');
      expect(passed, greaterThan(0));
    }
  }, skip: Platform.environment['RATEX_TEST'] != '1');
}
