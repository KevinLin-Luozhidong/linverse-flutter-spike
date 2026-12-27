import 'package:flutter/widgets.dart';

/// Web stub: ratex_flutter 0.1.16 has no Web support (Dart FFI only).
/// This placeholder keeps the Web build compiling but does NOT validate
/// formula rendering on Web. See docs/V0-toolchain.md BLOCKER-1.
Widget buildFormula(String latex, {double fontSize = 20}) {
  return Text(
    '[formula not rendered on Web yet] $latex',
    style: TextStyle(fontSize: fontSize * 0.7),
  );
}
