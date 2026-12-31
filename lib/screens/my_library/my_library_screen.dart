// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_route_observer.dart';
import '../../models/summary.dart';
import '../../services/database_service.dart';
import '../settings/settings_screen.dart';
import '../summary_result/summary_result_screen.dart';

/// My Library screen showing summaries stored in SQLite.
class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> with RouteAware {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  List<Summary> _summaries = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadSummaries();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() => _loadSummaries();

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSummaries() async {
    try {
      final summaries = await DatabaseService.instance.getSummaries(
        query: _searchController.text,
        filter: _selectedFilter,
      );
      if (!mounted) return;
      setState(() {
        _summaries = summaries;
        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load your library: $error';
      });
    }
  }

  Future<void> _filterSummaries(String query) => _loadSummaries();

  Future<void> _toggleFavorite(Summary summary) async {
    if (summary.id == null) return;
    try {
      await DatabaseService.instance.updateFavorite(summary.id!, !summary.isFavorite);
      await _loadSummaries();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update favorite: $error')),
      );
    }
  }

  Future<void> _confirmDelete(Summary summary) async {
    if (summary.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Summary?'),
        content: Text('Delete "${summary.title}" from your library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    try {
      final deleted = await DatabaseService.instance.deleteSummary(summary.id!);
      if (!mounted) return;
      await _loadSummaries();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted ? 'Summary deleted' : 'Summary was already deleted',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete summary: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: const Text('My library', style: TextStyle(color: AppColors.mainText, fontSize: 22, fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.softPrimary, borderRadius: BorderRadius.circular(16)),
              child: Text('${_summaries.length}', style: const TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: _filterSummaries,
                decoration: InputDecoration(
                  hintText: 'Search your summaries',
                  hintStyle: const TextStyle(color: AppColors.secondaryText, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.secondaryText, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: ['All', 'Recent', 'Favorites'].map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter);
                      _loadSummaries();
                    },
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _selectedFilter == filter ? Colors.white : AppColors.mainText, fontWeight: FontWeight.w600, fontSize: 13),
                    side: BorderSide(color: _selectedFilter == filter ? AppColors.primary : AppColors.border),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_loadError != null)
                _buildErrorState()
              else if (_summaries.isEmpty)
                _buildEmptyState()
              else
                ..._summaries.map((summary) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildSummaryItem(summary),
                )),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        backgroundColor: Theme.of(context).colorScheme.surface,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_outlined), label: 'My Library'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
          } else if (index == 2) {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          }
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = _searchController.text.trim().isNotEmpty;
    final filtered = hasSearch || _selectedFilter != 'All';
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            const Icon(Icons.bookmark_outline, color: AppColors.primary, size: 48),
            const SizedBox(height: 16),
            Text(filtered ? 'No matching summaries found' : 'Your library is waiting', style: const TextStyle(color: AppColors.mainText, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(filtered ? 'Try another keyword or filter.' : 'Summaries you save will appear here for offline review.', style: const TextStyle(color: AppColors.secondaryText, fontSize: 13), textAlign: TextAlign.center),
            if (hasSearch) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () { _searchController.clear(); _loadSummaries(); }, child: const Text('Clear Search')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(children: [
        Text(_loadError!, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _loadSummaries, child: const Text('Retry')),
      ]),
    ),
  );

  Widget _buildSummaryItem(Summary summary) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SummaryResultScreen(summary: summary))),
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(summary.title, style: const TextStyle(color: AppColors.mainText, fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(summary.summaryText, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
            ])),
            IconButton(icon: Icon(summary.isFavorite ? Icons.favorite : Icons.favorite_outline, color: summary.isFavorite ? AppColors.error : AppColors.secondaryText, size: 20), onPressed: () => _toggleFavorite(summary), padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'delete') _confirmDelete(summary);
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(decoration: BoxDecoration(color: AppColors.softPrimary, borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), child: Text(summary.summaryLength, style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700))),
            Text(_formatDate(summary.createdAt), style: const TextStyle(color: AppColors.secondaryText, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }
}
