// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../main.dart';
import '../models/cash_entry.dart';
import '../services/hive_service.dart';
import '../services/export_service.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/custom_banner_ad.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  List<CashEntry> _entries = [];
  List<CashEntry> _filteredEntries = [];
  bool _isLoading = true;
  String _searchQuery = '';
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() async {
    setState(() => _isLoading = true);

    try {
      _entries = HiveService().getAllCashEntries();
      _filteredEntries = List.from(_entries);
    } catch (e) {
      print('Error loading history: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterEntries() {
    _filteredEntries = _entries.where((entry) {
      // Search filter
      bool matchesSearch = _searchQuery.isEmpty ||
          entry.formattedAmount
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (entry.title?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false);

      // Date filter
      bool matchesDate = _dateRange == null ||
          (entry.timestamp.isAfter(
                  _dateRange!.start.subtract(const Duration(days: 1))) &&
              entry.timestamp
                  .isBefore(_dateRange!.end.add(const Duration(days: 1))));

      return matchesSearch && matchesDate;
    }).toList();
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Entries'),
        content: TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
              _filterEntries();
            });
          },
          decoration: const InputDecoration(
            hintText: 'Search by amount or title...',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _filteredEntries = List.from(_entries);
              });
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showDateRangeDialog() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _filterEntries();
      });
    }
  }

  void _exportData() async {
    if (_filteredEntries.isEmpty) {
      _showErrorSnackBar('No data to export');
      return;
    }

    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Data'),
        content: const Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'csv'),
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'pdf'),
            child: const Text('PDF'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (choice != null && mounted) {
      final success = choice == 'pdf'
          ? await ExportService().exportToPDF(_filteredEntries)
          : await ExportService().exportToCSV(_filteredEntries);

      if (success) {
        _showSuccessSnackBar(AppConstants.exportSuccessMessage);
      } else {
        _showErrorSnackBar(AppConstants.exportErrorMessage);
      }
    }
  }

  void _deleteEntry(CashEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: Text(
            'Are you sure you want to delete this entry?\n\n${entry.formattedAmount}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await HiveService().deleteCashEntry(entry.id);
        _loadHistory();
        _showSuccessSnackBar(AppConstants.deleteSuccessMessage);
      } catch (e) {
        _showErrorSnackBar(AppConstants.deleteErrorMessage);
      }
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: AppConstants.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(premiumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            onPressed: _showSearchDialog,
            icon: const Icon(Icons.search),
            tooltip: 'Search',
          ),
          IconButton(
            onPressed: _showDateRangeDialog,
            icon: const Icon(Icons.date_range),
            tooltip: 'Filter by date',
          ),
          IconButton(
            onPressed: _exportData,
            icon: const Icon(Icons.share),
            tooltip: 'Export data',
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner Ad (only for non-premium users)
          if (!isPremium) const CustomBannerAd(),

          // Filters Display
          if (_searchQuery.isNotEmpty || _dateRange != null)
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Filters: ${_searchQuery.isNotEmpty ? 'Search: $_searchQuery' : ''}'
                      '${_dateRange != null ? ' Date: ${_dateRange!.start.day}/${_dateRange!.start.month} - ${_dateRange!.end.day}/${_dateRange!.end.month}' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                        _dateRange = null;
                        _filteredEntries = List.from(_entries);
                      });
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ).animate().slide(),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredEntries.isEmpty
                    ? _buildEmptyState()
                    : _buildHistoryList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _entries.isEmpty ? Icons.history_outlined : Icons.search_off,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            _entries.isEmpty ? 'No History Yet' : 'No Results Found',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _entries.isEmpty
                ? 'Your saved cash counts will appear here'
                : 'Try adjusting your search criteria',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: _filteredEntries.length,
      itemBuilder: (context, index) {
        final entry = _filteredEntries[index];
        return _buildHistoryItem(entry, index);
      },
    );
  }

  Widget _buildHistoryItem(CashEntry entry, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppConstants.primaryGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Icon(
            Icons.account_balance_wallet,
            color: AppConstants.primaryGreen,
          ),
        ),
        title: Text(
          entry.formattedAmount,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.formattedDate),
            const SizedBox(height: 4),
            Text(
              entry.summary,
              style: TextStyle(
                color: AppConstants.primaryGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              _deleteEntry(entry);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Denomination Breakdown:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.denominations.entries
                      .where((e) => e.value > 0)
                      .map((e) {
                    final denom = e.key;
                    final count = e.value;
                    final color = AppConstants.denominationColors[denom] ??
                        AppConstants.primaryGreen;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        border: Border.all(color: color.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '₹$denom × $count',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 50))
        .slideInRight(begin: 0.3);
  }
}

extension on Animate {
  Widget slideInRight({required double begin}) {
    throw UnimplementedError('slideInRight is not implemented');
  }
}
