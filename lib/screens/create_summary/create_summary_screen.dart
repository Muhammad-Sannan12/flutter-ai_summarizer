// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/settings_service.dart';
import '../processing/processing_screen.dart';

/// Screen for creating a new summary.
/// Allows users to paste or type notes and select summary length preference.
class CreateSummaryScreen extends StatefulWidget {
  const CreateSummaryScreen({super.key});

  @override
  State<CreateSummaryScreen> createState() => _CreateSummaryScreenState();
}

class _CreateSummaryScreenState extends State<CreateSummaryScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isTextEntered = false;
  String _selectedLength = 'Medium';

  @override
  void initState() {
    super.initState();
    _selectedLength = SettingsService.instance.defaultLength;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleGenerateSummary() {
    final inputText = _textController.text.trim();
    if (inputText.isNotEmpty && mounted) {
      // Navigate to processing screen with text and summary length
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ProcessingScreen(
            inputText: inputText,
            summaryLength: _selectedLength,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('New summary'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'What would you like to understand?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your notes below and NoteAI will turn them into a focused study guide.',
                style: TextStyle(
                  color: scheme.onSurface.withOpacity(0.65),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),
              // Text input field
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _textController,
                  maxLines: 12,
                  minLines: 10,
                  onChanged: (value) {
                    setState(() {
                      _isTextEntered = value.trim().isNotEmpty;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Paste lecture notes, an article, or any text here…',
                    hintStyle: TextStyle(
                      color: scheme.onSurface.withOpacity(0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Character count info
              Text(
                '${_textController.text.length} characters',
                style: TextStyle(
                  color: scheme.onSurface.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 32),
              // Summary Length Selection
              Text(
                'How much detail do you need?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildLengthOption(
                      label: 'Short',
                      value: 'Short',
                      selected: _selectedLength == 'Short',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildLengthOption(
                      label: 'Medium',
                      value: 'Medium',
                      selected: _selectedLength == 'Medium',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildLengthOption(
                      label: 'Detailed',
                      value: 'Detailed',
                      selected: _selectedLength == 'Detailed',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Generate Summary button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isTextEntered ? _handleGenerateSummary : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Generate Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a summary length option button
  Widget _buildLengthOption({
    required String label,
    required String value,
    required bool selected,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLength = value;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : scheme.outlineVariant,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? scheme.onPrimary : scheme.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
