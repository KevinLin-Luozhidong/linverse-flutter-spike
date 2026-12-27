import 'package:flutter_test/flutter_test.dart';
import 'package:linverse_flutter_spike/main.dart';

void main() {
  test('fake formula samples are present', () {
    expect(SpikeHomePage.fakeFormulas, isNotEmpty);
    expect(SpikeHomePage.fakeFormulas.first, contains(r'\frac'));
  });
}
