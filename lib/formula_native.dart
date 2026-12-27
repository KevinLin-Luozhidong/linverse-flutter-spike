import 'package:flutter/widgets.dart';
import 'package:ratex_flutter/ratex_flutter.dart';

/// Native (Android/iOS/macOS/Windows/Linux): real RaTeX FFI rendering.
Widget buildFormula(String latex, {double fontSize = 20}) {
  return RaTeXWidget(
    latex: latex,
    fontSize: fontSize,
    onError: (e) => debugPrint('RaTeX error: $e'),
  );
}
