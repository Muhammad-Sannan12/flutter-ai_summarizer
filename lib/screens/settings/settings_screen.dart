// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_route_observer.dart';
import '../../services/database_service.dart';
import '../../services/settings_service.dart';
import '../my_library/my_library_screen.dart';

/// Settings screen for app configuration and preferences.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with RouteAware {
  String _selectedTheme = 'Light';
  String _defaultLength = 'Medium';
  String _outputStyle = 'Bullets';
  String _language = 'English';
  String _fontSize = 'Medium';
  StorageStatistics? _storageStatistics;
  bool _isLoadingStorage = true;
  String _appVersion = 'Loading...';

  @override
  void initState() {
    super.initState();
    final preferences = SettingsService.instance;
    _selectedTheme = preferences.theme;
    _defaultLength = preferences.defaultLength;
    _outputStyle = preferences.outputStyle;
    _language = preferences.language;
    _fontSize = preferences.fontSize;
    _loadStorageStatistics();
    _loadAppVersion();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() => _loadStorageStatistics();

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadStorageStatistics() async {
    try {
      final statistics = await DatabaseService.instance.getStorageStatistics();
      if (!mounted) return;
      setState(() {
        _storageStatistics = statistics;
        _isLoadingStorage = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _storageStatistics = null;
        _isLoadingStorage = false;
      });
    }
  }

  String _formatStorageSize(int? bytes) {
    if (bytes == null) return 'Unavailable';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _appVersion = '${info.version}+${info.buildNumber}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          'Settings',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // APPEARANCE Section
              _buildSectionTitle('APPEARANCE'),
              const SizedBox(height: 12),
              _buildSettingCard(
                label: 'Theme',
                options: ['Light', 'Dark', 'System'],
                selectedValue: _selectedTheme,
                onChanged: (value) {
                  setState(() => _selectedTheme = value);
                  SettingsService.instance.setTheme(value);
                },
              ),
              const SizedBox(height: 24),
              // SUMMARY PREFERENCES Section
              _buildSectionTitle('SUMMARY PREFERENCES'),
              const SizedBox(height: 12),
              _buildSettingCard(
                label: 'Default Length',
                options: ['Short', 'Medium', 'Detailed'],
                selectedValue: _defaultLength,
                onChanged: (value) {
                  setState(() => _defaultLength = value);
                  SettingsService.instance.setDefaultLength(value);
                },
              ),
              const SizedBox(height: 12),
              _buildSettingCard(
                label: 'Output Style',
                options: ['Bullets', 'Paragraph', 'Takeaways'],
                selectedValue: _outputStyle,
                onChanged: (value) {
                  setState(() => _outputStyle = value);
                  SettingsService.instance.setOutputStyle(value);
                },
              ),
              const SizedBox(height: 12),
              _buildSettingCard(
                label: 'Language',
                options: ['English', 'Urdu'],
                selectedValue: _language,
                onChanged: (value) {
                  setState(() => _language = value);
                  SettingsService.instance.setLanguage(value);
                },
              ),
              const SizedBox(height: 24),
              // READING PREFERENCES Section
              _buildSectionTitle('READING PREFERENCES'),
              const SizedBox(height: 12),
              _buildSettingCard(
                label: 'Font Size',
                options: ['Small', 'Medium', 'Large'],
                selectedValue: _fontSize,
                onChanged: (value) {
                  setState(() => _fontSize = value);
                  SettingsService.instance.setFontSize(value);
                },
              ),
              const SizedBox(height: 24),
              // STORAGE Section
              _buildSectionTitle('STORAGE'),
              const SizedBox(height: 12),
              _buildStorageCard(),
              const SizedBox(height: 24),
              // ABOUT APP Section
              _buildSectionTitle('ABOUT APP'),
              const SizedBox(height: 12),
              _buildAboutCard(),
              const SizedBox(height: 24),
              _buildSectionTitle('PREFERENCES'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showResetPreferencesDialog,
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset Preferences'),
                ),
              ),
              const SizedBox(height: 24),
              // CLEAR ALL DATA Section
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFFFCDCD),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Clear all history?',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This will permanently delete all ${_storageStatistics?.summaryCount ?? 0} saved summaries from your device.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        _showClearHistoryDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Clear History',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        backgroundColor: scheme.surface,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outlined),
            label: 'My Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/home',
              (route) => false,
            );
          } else if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const MyLibraryScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSettingCard({
    required String label,
    required List<String> options,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map((option) => ChoiceChip(
                      label: Text(option),
                      selected: selectedValue == option,
                      onSelected: (selected) {
                        if (selected) {
                          onChanged(option);
                        }
                      },
                      backgroundColor: scheme.surface,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selectedValue == option
                            ? scheme.onPrimary
                            : scheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      side: BorderSide(
                        color: selectedValue == option
                            ? AppColors.primary
                            : scheme.outlineVariant,
                        width: 1,
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStorageCard() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                    Text(
                'Local Storage Usage',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _isLoadingStorage
                    ? 'Calculating...'
                    : '${_formatStorageSize(_storageStatistics?.sizeBytes)} • ${_storageStatistics?.summaryCount ?? 0} notes',
                style: TextStyle(
                  color: scheme.onSurface.withOpacity(0.65),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: null,
              minHeight: 8,
              backgroundColor: scheme.outlineVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _showClearHistoryDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
            ),
            child: const Text(
              'Clear History',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Version',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _appVersion,
                style: TextStyle(
                  color: scheme.onSurface.withOpacity(0.65),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _showPrivacyDialog,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: scheme.onSurface.withOpacity(0.65),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _showAboutDialog,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'About NoteAI',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: scheme.onSurface.withOpacity(0.65),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text(
          'This will permanently delete all saved summaries. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await DatabaseService.instance.deleteAllSummaries();
                await _loadStorageStatistics();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('History cleared successfully'),
                    backgroundColor: AppColors.success,
                  ),
                );
              } catch (error) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not clear history: $error')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showResetPreferencesDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Preferences?'),
        content: const Text(
          'Restore Light theme, Medium length, Bullets and English? Saved summaries will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await SettingsService.instance.reset();
              if (!mounted) return;
              setState(() {
                _selectedTheme = 'Light';
                _defaultLength = 'Medium';
                _outputStyle = 'Bullets';
                _language = 'English';
                _fontSize = 'Medium';
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacy'),
        content: const Text(
          'Notes sent for summarization are sent to OpenAI. Saved summaries remain locally in SQLite. This prototype uses a direct client-side API key, which can be extracted from a distributed app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'NoteAI',
      applicationVersion: '1.0.0+1',
      applicationLegalese: 'Smart Notes Summarizer',
      children: const [
        Text('An educational notes summarizer for clearer, faster study.'),
      ],
    );
  }
}
