import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import 'diagrams.dart';
import 'formulas.dart';
import 'spike_data.dart';

void main() => runApp(const SpikeApp());

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
        title: 'Linverse Flutter Spike',
        home: SpikeHomePage(),
      );
}

void openPage(BuildContext context, String title, Widget body) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => Scaffold(appBar: AppBar(title: Text(title)), body: body),
  ));
}

class SpikeHomePage extends StatelessWidget {
  const SpikeHomePage({super.key});

  static const pages = <String, Widget>{
    'V1 公式样本': FormulaPage(),
    'V2 PDF': PdfPage(),
    'V4 物理图示': DiagramPage(),
    'V5 拍照上传': UploadPage(),
    'V6 流式回答与离线词典': AnswerPage(),
    'V8 闭环': AnswerPage(walkthrough: true),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Linverse · 阶段 0 验证台')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('仅验证 · 模拟数据 · 不连接正式服务'),
            for (final page in pages.entries)
              ListTile(
                title: Text(page.key),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openPage(context, page.key, page.value),
              ),
          ],
        ),
      );
}

final _pdfReady = pdfrxFlutterInitialize();

class PdfPage extends StatefulWidget {
  const PdfPage({super.key});

  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  final pageCount = ValueNotifier<int?>(null);

  @override
  void dispose() {
    pageCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: _pdfReady,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Text('PDF 初始化失败：${snapshot.error}');
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              ValueListenableBuilder<int?>(
                valueListenable: pageCount,
                builder: (_, count, _) => Text('共 ${count ?? '…'} 页 · 滚动翻页 / 双指缩放'),
              ),
              Expanded(
                child: PdfViewer.asset(
                  'assets/sample.pdf',
                  params: PdfViewerParams(onViewerReady: (document, controller) {
                    if (mounted) pageCount.value = document.pages.length;
                  }),
                ),
              ),
            ],
          );
        },
      );
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    final result = estimateCompression(10000000);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.add_a_photo),
          onPressed: () => setState(() => selected = !selected),
          label: Text(selected ? '移除图片' : '拍照 / 选图（模拟）'),
        ),
        if (selected)
          Text('示例 10,000,000 字节 → 宽高各缩至 ${(result.scale * 100).toStringAsFixed(1)}%'
              ' → 预计 ${result.bytes} 字节'),
        const Divider(),
        const Text('目标 < 4,000,000 字节。小图保留；大图预留 10% 余量。\n'
            '按像素面积估算：新字节数 ≈ 原字节数 × 缩放比²。\n'
            '实际接入需重编码并复查字节数，超限继续降尺寸或质量。此处不读取或上传文件。'),
      ],
    );
  }
}

class AnswerPage extends StatefulWidget {
  const AnswerPage({super.key, this.walkthrough = false});
  final bool walkthrough;

  @override
  State<AnswerPage> createState() => _AnswerPageState();
}

class _AnswerPageState extends State<AnswerPage> {
  static const words = [
    '先看', '水平面上', '的小车。', '它的', '质量', '为 2 kg，', '受到', '向右', '10 N 的拉力',
    '和向左', '4 N 的摩擦力。', '\n竖直方向', '重力', '与支持力', '平衡，', '因此', '只需分析',
    '水平方向。', '取向右', '为正方向，', '合力', '为 6 N。', '\n由牛顿', '第二定律，',
    '加速度', '等于', '合力', '除以质量，', '方向', '与合力相同。', '若小车', '从静止',
    '开始运动，', '且合力不变，', '则每秒', '速度', '向右增加', '3 m/s。',
    r'$$a', r'=\frac{F_{\mathrm{net}}}{m}', r'=\frac{10-4}{2}',
    r'=3\,\mathrm{m/s^2}',
  ];
  bool loggedIn = false;
  bool offline = false;
  String query = '';
  Stream<String>? answer;

  void start() => setState(() {
        answer = streamPrefixes(words, const Duration(milliseconds: 110));
      });

  @override
  Widget build(BuildContext context) {
    final demo = widget.walkthrough;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!demo) ...[
          SwitchListTile(
            title: const Text('模拟断网'),
            value: offline,
            onChanged: (value) => setState(() {
              offline = value;
              if (offline) answer = null;
            }),
          ),
          if (offline) const Text('网络已断开，回答已停止。仍可使用离线词典。'),
          TextField(
            decoration: const InputDecoration(labelText: '离线查词：力 / 加速度 / 惯性'),
            onChanged: (value) => setState(() => query = value),
          ),
          if (query.trim().isNotEmpty) Text(lookup(query) ?? '离线词典未收录'),
          const SizedBox(height: 16),
        ],
        if (demo && !loggedIn)
          FilledButton(
            onPressed: () => setState(() => loggedIn = true),
            child: const Text('模拟登录'),
          )
        else if (answer == null)
          FilledButton(
            onPressed: offline ? null : start,
            child: Text(demo ? '模拟选图并提问' : '开始模拟 SSE'),
          )
        else
          StreamBuilder<String>(
            key: ObjectKey(answer),
            stream: answer,
            builder: (context, snapshot) {
              final parts = (snapshot.data ?? '正在生成…').split(r'$$');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(parts.first),
                  if (parts.length > 1) formula(parts.last),
                  if (snapshot.connectionState == ConnectionState.done)
                    demo
                        ? FilledButton(
                            onPressed: () => openPage(context, 'V2 PDF', const PdfPage()),
                            child: const Text('查看 PDF'),
                          )
                        : TextButton(onPressed: start, child: const Text('重新生成')),
                ],
              );
            },
          ),
      ],
    );
  }
}
