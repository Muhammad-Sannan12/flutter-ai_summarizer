// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Summary'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Paste Your Text',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter the text or notes you want to summarize',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 24),
              // Text input field
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  maxLines: 10,
                  minLines: 8,
                  onChanged: (value) {
                    setState(() {
                      _isTextEntered = value.trim().isNotEmpty;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'Paste your notes here...',
                    hintStyle: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  style: const TextStyle(
                    color: AppColors.mainText,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Character count info
              Text(
                '${_textController.text.length} characters',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 32),
              // Summary Length Selection
              Text(
                'Summary Length',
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
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLength = value;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.withOpacity(0.2),
            width: 2,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.mainText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
