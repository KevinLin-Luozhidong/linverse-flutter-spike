import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import 'formula_stub.dart'
    if (dart.library.io) 'formula_native.dart';

/// Stage-0 validation spike. Fake data only, no secrets, no production APIs.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pdfrxFlutterInitialize();
  runApp(const SpikeApp());
}

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Linverse Flutter Spike',
      home: const SpikeHomePage(),
    );
  }
}

class SpikeHomePage extends StatelessWidget {
  const SpikeHomePage({super.key});

  static const fakeFormulas = <String>[
    r'\frac{-b \pm \sqrt{b^2-4ac}}{2a}',
    r'E = mc^2',
    r'\sum_{n=1}^{\infty} \frac{1}{n^2} = \frac{\pi^2}{6}',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Linverse Flutter Spike (V0)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Fake-data validation build. Not the production app.'),
          const SizedBox(height: 16),
          for (final latex in fakeFormulas) ...[
            buildFormula(latex, fontSize: 24),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PdfPage()),
            ),
            child: const Text('Open fake sample PDF (pdfrx)'),
          ),
        ],
      ),
    );
  }
}

class PdfPage extends StatelessWidget {
  const PdfPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('pdfrx sample')),
      body: PdfViewer.asset('assets/sample.pdf'),
    );
  }
}
