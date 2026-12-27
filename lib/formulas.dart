import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;

import 'spike_data.dart';

Widget formula(String source, {VoidCallback? onFailure}) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: tex.Math.tex(
      source,
      mathStyle: tex.MathStyle.display,
      onErrorFallback: (_) {
        onFailure?.call();
        return Text('暂无法渲染：$source', style: const TextStyle(color: Colors.red));
      },
    ),
  );
}

class FormulaPage extends StatefulWidget {
  const FormulaPage({super.key});

  @override
  State<FormulaPage> createState() => _FormulaPageState();
}

class _FormulaPageState extends State<FormulaPage> {
  late final samples = rootBundle.loadString(sampleAsset).then(parseSamples);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FormulaSample>>(
      future: samples,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('样本加载失败：${snapshot.error}');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return _SampleReport(samples: snapshot.data!);
      },
    );
  }
}

class _SampleReport extends StatefulWidget {
  const _SampleReport({required this.samples});
  final List<FormulaSample> samples;

  @override
  State<_SampleReport> createState() => _SampleReportState();
}

class _SampleReportState extends State<_SampleReport> {
  final failures = <String>{};
  final report = ValueNotifier<List<String>?>(null);
  bool pending = false;

  void publishAfterBuild() {
    if (pending) return;
    pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pending = false;
      if (mounted) report.value = failures.toList();
    });
  }

  @override
  void dispose() {
    report.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (report.value == null) publishAfterBuild();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.all(12),
            child: ValueListenableBuilder<List<String>?>(
              valueListenable: report,
              builder: (context, ids, _) {
                if (ids == null) return const Text('正在渲染全部样本…');
                return Text('成功 ${widget.samples.length - ids.length}（未回退，语义待核）'
                    ' · 失败 ${ids.length}\n失败 ID：${ids.isEmpty ? '无' : ids.join('、')}');
              },
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PartialFormula(),
                for (final sample in widget.samples) ...[
                  const Divider(),
                  Text('${sample.id}   ${sample.latex}'),
                  formula(sample.latex, onFailure: () {
                    if (failures.add(sample.id)) publishAfterBuild();
                  }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PartialFormula extends StatefulWidget {
  const _PartialFormula();

  @override
  State<_PartialFormula> createState() => _PartialFormulaState();
}

class _PartialFormulaState extends State<_PartialFormula> {
  static const words = [
    r'\sum_{', 'n=1', '}', '^{', r'\infty', '}', r'\frac{', '1', '}{',
    'n^2', '}', '=', r'\frac{', r'\pi', '^2', '}{', '6', '}',
  ];
  Stream<String>? stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String>(
      key: ObjectKey(stream),
      stream: stream,
      builder: (context, snapshot) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton(
            onPressed: snapshot.connectionState == ConnectionState.active
                ? null
                : () => setState(() {
                    stream = streamPrefixes(words, const Duration(milliseconds: 250));
                  }),
            child: const Text('逐词输入公式（不计入样本）'),
          ),
          if (snapshot.hasData) ...[Text(snapshot.data!), formula(snapshot.data!)],
        ],
      ),
    );
  }
}
