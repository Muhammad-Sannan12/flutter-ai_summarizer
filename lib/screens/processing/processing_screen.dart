// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../services/openai_service.dart';
import '../../services/settings_service.dart';

/// Processing screen shown while OpenAI generates a summary.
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
  late final OpenAIService _openAIService;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _openAIService = OpenAIService();
    _setupAnimation();
    _generateSummary();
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

  Future<void> _generateSummary() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final summary = await _openAIService.summarize(
        originalText: widget.inputText,
        summaryLength: widget.summaryLength,
        outputStyle: SettingsService.instance.outputStyle,
        language: SettingsService.instance.language,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        '/summary_result',
        arguments: summary,
      );
    } on OpenAIServiceException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('Could not generate a summary. Please try again.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      '/error',
      arguments: {
        'inputText': widget.inputText,
        'summaryLength': widget.summaryLength,
        'message': message,
        'onRetry': (BuildContext errorContext) {
          Navigator.of(errorContext).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ProcessingScreen(
                inputText: widget.inputText,
                summaryLength: widget.summaryLength,
              ),
            ),
          );
        },
      },
    );
  }

  @override
  void dispose() {
    _openAIService.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _rotationAnimation,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary, width: 4),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [
                      BoxShadow(color: Color(0x245146E5), blurRadius: 24, offset: Offset(0, 12)),
                    ],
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
              Text(
                'Making your notes clearer',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Finding the important ideas and shaping them into a study-ready summary…',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
