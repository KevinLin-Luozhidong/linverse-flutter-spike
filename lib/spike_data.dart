import 'dart:convert';
import 'dart:math' as math;

const sampleAsset = 'assets/formula_samples.json';

typedef FormulaSample = ({String id, String latex});

List<FormulaSample> parseSamples(String source) {
  final root = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final row in root['samples'] as List)
      (id: row['id'] as String, latex: row['latex'] as String),
  ];
}

const uploadLimit = 4000000;

({double scale, int bytes}) estimateCompression(int originalBytes) {
  if (originalBytes <= 0) throw ArgumentError.value(originalBytes);
  if (originalBytes < uploadLimit) return (scale: 1.0, bytes: originalBytes);
  final scale = math.sqrt(uploadLimit * 0.9 / originalBytes);
  return (scale: scale, bytes: (originalBytes * scale * scale).ceil());
}

const dictionary = {
  '力': '物体之间的相互作用，单位为牛顿（N）。',
  '加速度': '速度变化量与所用时间之比，单位为 m/s²。',
  '惯性': '物体保持原有运动状态的性质。',
};

String? lookup(String word) => dictionary[word.trim()];

Stream<String> streamPrefixes(List<String> words, Duration delay) async* {
  final buffer = StringBuffer();
  for (final word in words) {
    await Future<void>.delayed(delay);
    buffer.write(word);
    yield buffer.toString();
  }
}
