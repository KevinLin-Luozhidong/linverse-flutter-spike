import 'package:flutter/widgets.dart';
import 'package:ratex_flutter/ratex_flutter.dart';

String expandPhysics(String latex) => latex.replaceAllMapped(
  RegExp(r'\\(unit|vect)(?=\s*\{)'),
  (match) => match[1] == 'unit' ? r'\mathrm' : r'\vec',
);

Widget buildFormula(String latex, {VoidCallback? onFailure}) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: RaTeXWidget(
      latex: expandPhysics(latex),
      fontSize: 20,
      onError: (_) => onFailure?.call(),
    ),
  );
}
