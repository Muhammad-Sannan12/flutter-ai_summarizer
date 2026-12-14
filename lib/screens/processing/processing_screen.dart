// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Sample generated summary data model
class GeneratedSummary {
  final String title;
  final String summary;
  final List<String> keyPoints;
  final int originalWordCount;
  final int summaryWordCount;

  GeneratedSummary({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.originalWordCount,
    required this.summaryWordCount,
  });
}

/// Processing screen shown while content is being summarized.
/// Simulates AI processing with a loading animation.
class ProcessingScreen extends StatefulWidget {
  final String inputText;
  final String summaryLength;

  const ProcessingScreen({
    super.key,
    required this.inputText,
    required this.summaryLength,
  });

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
    _simulateProcessing();
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );
  }

  /// Simulates AI processing with a delay, then navigates to result
  void _simulateProcessing() async {
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      // Generate sample summary based on input length
      final summary = _generateSampleSummary();
      
      // Navigate to summary result
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          '/summary_result',
          arguments: summary,
        );
      }
    }
  }

  /// Generates sample summary data based on input
  GeneratedSummary _generateSampleSummary() {
    final wordCount = widget.inputText.split(' ').length;
    
    // Sample summaries based on length preference
    final sampleSummaries = {
      'Short': {
        'summary': 'This is a concise summary of the provided text, capturing the main ideas in a brief and comprehensive manner. The key concepts have been extracted and presented in an easy-to-read format.',
        'wordCount': (wordCount * 0.25).toInt(),
      },
      'Medium': {
        'summary': 'This is a balanced summary that provides essential information while maintaining context. The text has been condensed to highlight the most important points, key arguments, and supporting details. This length is suitable for quick understanding without excessive detail.',
        'wordCount': (wordCount * 0.50).toInt(),
      },
      'Detailed': {
        'summary': 'This is a comprehensive summary that preserves most of the original content\'s nuance and detail. While condensed from the original, it maintains important context, examples, and explanations. This length is ideal for in-depth understanding and detailed review. The summary includes relevant supporting information and maintains the logical flow of the original text.',
        'wordCount': (wordCount * 0.70).toInt(),
      },
    };

    final selectedSummary = sampleSummaries[widget.summaryLength] ??
        sampleSummaries['Medium']!;

    return GeneratedSummary(
      title: 'Summarized Content',
      summary: selectedSummary['summary'] as String,
      keyPoints: [
        'Main concept clearly identified and explained',
        'Supporting points organized logically',
        'Key takeaways highlighted for reference',
        'Content condensed while maintaining meaning',
        'Professional formatting applied',
      ],
      originalWordCount: wordCount,
      summaryWordCount: selectedSummary['wordCount'] as int,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation during processing
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated processing circle
              RotationTransition(
                turns: _rotationAnimation,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.primary,
                      width: 4,
                    ),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Title
              Text(
                'Generating Summary',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Processing your text using AI technology...',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              // Summary length indicator
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  'Summary Length: ${widget.summaryLength}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
