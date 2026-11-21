import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.originalText,
    required this.length,
    required this.style,
  });

  final String originalText;
  final String length;
  final String style;

  static const _blue = Color(0xFF3D5BE3);
  static const _ink = Color(0xFF191D25);
  static const _muted = Color(0xFF606A7A);
  static const _border = Color(0xFFE1E5ED);

  static const _points = [
    'Plants turn sunlight, water and carbon dioxide into glucose and oxygen.',
    'The process happens in the chloroplasts, where chlorophyll absorbs light.',
    'Glucose feeds the plant; oxygen is released into the air.',
  ];

  String get _summaryText => _points.map((point) => '•  $point').join('\n\n');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                          color: _ink,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(width: 36, height: 44),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Summary',
                          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: _ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      children: [
                        _tag(length),
                        _tag(style),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: _border, width: 1.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < _points.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('•', style: TextStyle(fontSize: 18, height: 1.45, color: _ink)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _points[i],
                                    style: const TextStyle(fontSize: 17, height: 1.45, color: _ink),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _actionButton(context, 'Copy', _copy)),
                        const SizedBox(width: 8),
                        Expanded(child: _actionButton(context, 'Save', () => _message(context, 'Summary saved.'))),
                        const SizedBox(width: 8),
                        Expanded(child: _actionButton(context, 'Regenerate', () => _message(context, 'Summary regenerated.'))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: _border, width: 1.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Original text: ${_truncate(originalText)}',
                        style: const TextStyle(fontSize: 15, height: 1.35, color: _muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('New summary'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(color: const Color(0xFFE7ECFF), borderRadius: BorderRadius.circular(24)),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF304BB9))),
      );

  Widget _actionButton(BuildContext context, String label, VoidCallback onPressed) =>
      SizedBox(
        height: 44,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _ink,
            side: const BorderSide(color: Color(0xFFD9DEE8), width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        ),
      );

  String _truncate(String text) {
    final clean = text.trim();
    if (clean.length <= 112) return clean;
    return '${clean.substring(0, 112).trimRight()}...';
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _summaryText));
  }

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
