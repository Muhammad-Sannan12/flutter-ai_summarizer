// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../models/summary.dart';
import '../../services/database_service.dart';

/// Summary Result screen displaying the generated summary with key points.
/// Allows users to save or copy the summary.
class SummaryResultScreen extends StatefulWidget {
  final Summary summary;

  const SummaryResultScreen({
    super.key,
    required this.summary,
  });

  @override
  State<SummaryResultScreen> createState() => _SummaryResultScreenState();
}

class _SummaryResultScreenState extends State<SummaryResultScreen> {
  bool _isSaved = false;
  bool _isSaving = false;
  bool _showCopyFeedback = false;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.summary.id != null;
  }

  Future<void> _handleSave() async {
    if (_isSaving || _isSaved) return;
    setState(() => _isSaving = true);
    try {
      final savedSummary =
          await DatabaseService.instance.insertSummary(widget.summary);
      if (!mounted) return;
      setState(() {
        _isSaved = true;
        _isSaving = false;
      });
      Navigator.of(context).pushNamed(
        '/save_confirmation',
        arguments: savedSummary,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save summary: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleCopy() {
    Clipboard.setData(
      ClipboardData(text: widget.summary.summary),
    );

    setState(() {
      _showCopyFeedback = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showCopyFeedback = false;
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Summary copied to clipboard'),
        duration: Duration(seconds: 2),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reductionPercentage = widget.summary.originalWordCount == 0
        ? 0
        : ((widget.summary.originalWordCount - widget.summary.summaryWordCount) /
                    widget.summary.originalWordCount *
                100)
            .toInt();

    return WillPopScope(
      onWillPop: () async {
        // Allow back navigation - go back to home
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/home',
          (route) => false,
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Summary Result'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/home',
                (route) => false,
              );
            },
          ),
        ),
        body: Directionality(
          textDirection: widget.summary.language == 'Urdu'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: SingleChildScrollView(
            child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  widget.summary.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Summary statistics
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        '${widget.summary.originalWordCount} words',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        '${widget.summary.summaryWordCount} in summary (-$reductionPercentage%)',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Divider
                Divider(
                  color: Colors.grey.withOpacity(0.2),
                  height: 1,
                ),
                const SizedBox(height: 24),
                // Summary section
                Text(
                  'Generated Summary',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 18, offset: Offset(0, 8)),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    widget.summary.summary,
                    style: const TextStyle(
                      color: AppColors.mainText,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Divider
                Divider(
                  color: Colors.grey.withOpacity(0.2),
                  height: 1,
                ),
                const SizedBox(height: 24),
                // Key points section
                Text(
                  'Key Points',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                // Key points list
                ...widget.summary.keyPoints.asMap().entries.map((entry) {
                  final index = entry.key;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < widget.summary.keyPoints.length - 1
                          ? 12
                          : 0,
                    ),
                    child: _buildKeyPointItem(entry.value),
                  );
                }),
                const SizedBox(height: 24),
                // Divider
                Divider(
                  color: Colors.grey.withOpacity(0.2),
                  height: 1,
                ),
                const SizedBox(height: 24),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleSave,
                        icon: Icon(
                          _isSaved ? Icons.bookmark : Icons.bookmark_outline,
                          size: 20,
                        ),
                        label: Text(
                          _isSaving ? 'Saving...' : (_isSaved ? 'Saved' : 'Save'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSaved
                              ? AppColors.success
                              : AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _handleCopy,
                        icon: Icon(
                          _showCopyFeedback
                              ? Icons.check_circle
                              : Icons.content_copy,
                          size: 20,
                        ),
                        label: Text(
                          _showCopyFeedback ? 'Copied' : 'Copy',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _showCopyFeedback
                              ? AppColors.success
                              : AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Create New Summary button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/create_summary',
                        (route) => route.settings.name == '/home',
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Create Another Summary',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Go Home button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/home',
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a single key point item
  Widget _buildKeyPointItem(String keyPoint) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.check,
            size: 14,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            keyPoint,
            style: const TextStyle(
              color: AppColors.mainText,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
