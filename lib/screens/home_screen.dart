import 'package:flutter/material.dart';

import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _blue = Color(0xFF3D5BE3);
  static const _ink = Color(0xFF191D25);
  static const _muted = Color(0xFF606A7A);
  static const _border = Color(0xFFD9DEE8);

  final _textController = TextEditingController(
    text: 'Photosynthesis is the process plants use to turn sunlight, water and carbon dioxide into glucose and oxygen. It takes place in the chloroplasts, where chlorophyll absorbs light energy. The glucose feeds the plant, while the oxygen is released into the air that animals and people breathe.',
  );
  String _length = 'Medium';
  String _style = 'Bullets';
  int _tab = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _tab == 0 ? _summarizePage() : _otherPage(),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _summarizePage() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AI Summarizer', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: _ink, height: 1.15)),
              const SizedBox(height: 5),
              const Text('Paste text and get the key points.', style: TextStyle(fontSize: 15, color: _muted, height: 1.35)),
              const SizedBox(height: 18),
              Container(
                height: 232,
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1E5ED), width: 1.2)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Your text', style: TextStyle(fontSize: 14, color: _muted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Expanded(child: TextField(
                    controller: _textController,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(fontSize: 16, height: 1.42, color: _ink),
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero, hintText: 'Paste or type text to summarize'),
                  )),
                ]),
              ),
              const SizedBox(height: 16),
              _label('Length'),
              const SizedBox(height: 6),
              _options(['Short', 'Medium', 'Detailed'], _length, (v) => setState(() => _length = v)),
              const SizedBox(height: 16),
              _label('Style'),
              const SizedBox(height: 6),
              _options(['Bullets', 'Paragraph', 'Takeaways'], _style, (v) => setState(() => _style = v)),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, height: 52, child: FilledButton(
                onPressed: _summarize,
                style: FilledButton.styleFrom(backgroundColor: _blue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                child: const Text('Summarize'),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 14, color: _muted, fontWeight: FontWeight.w600));

  Widget _options(List<String> options, String selected, ValueChanged<String> onSelect) {
    return Row(children: [
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: SizedBox(height: 44, child: OutlinedButton(
          onPressed: () => onSelect(options[i]),
          style: OutlinedButton.styleFrom(
            backgroundColor: selected == options[i] ? _blue : Colors.white,
            foregroundColor: selected == options[i] ? Colors.white : _ink,
            side: BorderSide(color: selected == options[i] ? _blue : _border, width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: EdgeInsets.zero,
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(options[i])),
        ))),
      ],
    ]);
  }

  Widget _bottomBar() {
    const items = [(Icons.edit_outlined, 'Summarize'), (Icons.access_time, 'History'), (Icons.tune, 'Settings')];
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE1E5ED)))),
      child: SafeArea(top: false, child: SizedBox(height: 72, child: Row(children: [
        for (var i = 0; i < items.length; i++) Expanded(child: InkWell(
          onTap: () => setState(() => _tab = i),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(items[i].$1, size: 22, color: _tab == i ? _blue : _muted),
            const SizedBox(height: 4),
            Text(items[i].$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _tab == i ? _blue : _muted)),
          ]),
        )),
      ]))),
    );
  }

  Widget _otherPage() {
    final title = _tab == 1 ? 'History' : 'Settings';
    return Center(child: Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: _ink)));
  }

  void _summarize() {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add some text to summarize.')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => ResultScreen(
        originalText: _textController.text,
        length: _length,
        style: _style,
      ),
    ));
  }
}
