import 'dart:js_interop';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

@JS('linverseMath')
external JSBoolean renderMath(JSString latex, web.HTMLDivElement element);

Widget buildFormula(String latex, {VoidCallback? onFailure}) => SizedBox(
  height: 120,
  child: HtmlElementView.fromTagName(
    key: ValueKey(latex),
    tagName: 'div',
    onElementCreated: (element) {
      final host = element as web.HTMLDivElement;
      host.style.overflow = 'auto';
      if (!renderMath(latex.toJS, host).toDart) onFailure?.call();
    },
  ),
);
