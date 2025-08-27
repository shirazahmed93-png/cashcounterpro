import 'package:hive_flutter/hive_flutter.dart';
import '../models/cash_entry.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  static const String _cashEntriesBox = 'cash_entries';
  static const String _settingsBoxName = 'settings';
  static const String _premiumBoxName = 'premium';

  Box<CashEntry>? _cashBox;
  Box<dynamic>? _settingsBox;
  Box<dynamic>? _premiumBox;

  Future<void> init() async {
    try {
      _cashBox = await Hive.openBox<CashEntry>(_cashEntriesBox);
      _settingsBox = await Hive.openBox(_settingsBoxName);
      _premiumBox = await Hive.openBox(_premiumBoxName);
      print('✅ Hive Service initialized successfully');
    } catch (e) {
      print('❌ Failed to initialize Hive Service: $e');
      rethrow;
    }
  }

  // Cash Entries Operations
  Future<void> saveCashEntry(CashEntry entry) async {
    try {
      await _cashBox?.put(entry.id, entry);
      print('💰 Cash entry saved: ${entry.formattedAmount}');
    } catch (e) {
      print('❌ Failed to save cash entry: $e');
      rethrow;
    }
  }

  List<CashEntry> getAllCashEntries() {
    try {
      return _cashBox?.values.toList().reversed.toList() ?? [];
    } catch (e) {
      print('❌ Failed to get cash entries: $e');
      return [];
    }
  }

  Future<void> deleteCashEntry(String id) async {
    try {
      await _cashBox?.delete(id);
      print('🗑️ Cash entry deleted: $id');
    } catch (e) {
      print('❌ Failed to delete cash entry: $e');
      rethrow;
    }
  }

  Future<void> updateCashEntry(CashEntry entry) async {
    try {
      await _cashBox?.put(entry.id, entry);
      print('📝 Cash entry updated: ${entry.formattedAmount}');
    } catch (e) {
      print('❌ Failed to update cash entry: $e');
      rethrow;
    }
  }

  CashEntry? getCashEntry(String id) {
    try {
      return _cashBox?.get(id);
    } catch (e) {
      print('❌ Failed to get cash entry: $e');
      return null;
    }
  }

  // Statistics
  double getTotalCashAmount() {
    try {
      final entries = getAllCashEntries();
      return entries.fold<double>(0, (sum, entry) => sum + entry.totalAmount);
    } catch (e) {
      print('❌ Failed to calculate total amount: $e');
      return 0.0;
    }
  }

  int getTotalTransactions() {
    return _cashBox?.length ?? 0;
  }

  List<CashEntry> getCashEntriesByDateRange(DateTime start, DateTime end) {
    try {
      final entries = getAllCashEntries();
      return entries.where((entry) {
        return entry.timestamp
                .isAfter(start.subtract(const Duration(days: 1))) &&
            entry.timestamp.isBefore(end.add(const Duration(days: 1)));
      }).toList();
    } catch (e) {
      print('❌ Failed to get entries by date range: $e');
      return [];
    }
  }

  Map<int, int> getTotalDenominationCounts() {
    try {
      final entries = getAllCashEntries();
      Map<int, int> totals = {
        2000: 0,
        500: 0,
        200: 0,
        100: 0,
        50: 0,
        20: 0,
        10: 0,
        5: 0,
        2: 0,
        1: 0
      };

      for (final entry in entries) {
        entry.denominations.forEach((denom, count) {
          totals[denom] = (totals[denom] ?? 0) + count;
        });
      }

      return totals;
    } catch (e) {
      print('❌ Failed to get denomination totals: $e');
      return {};
    }
  }

  // Settings Operations
  Future<void> saveSetting<T>(String key, T value) async {
    try {
      await _settingsBox?.put(key, value);
      print('⚙️ Setting saved: $key = $value');
    } catch (e) {
      print('❌ Failed to save setting: $e');
      rethrow;
    }
  }

  T? getSetting<T>(String key, {T? defaultValue}) {
    try {
      return _settingsBox?.get(key, defaultValue: defaultValue) as T?;
    } catch (e) {
      print('❌ Failed to get setting: $e');
      return defaultValue;
    }
  }

  Future<void> deleteSetting(String key) async {
    try {
      await _settingsBox?.delete(key);
      print('🗑️ Setting deleted: $key');
    } catch (e) {
      print('❌ Failed to delete setting: $e');
      rethrow;
    }
  }

  // Premium Operations
  Future<void> setPremiumStatus(bool isPremium) async {
    try {
      await _premiumBox?.put('is_premium', isPremium);
      await _premiumBox?.put(
          'premium_activated_at', DateTime.now().millisecondsSinceEpoch);
      print('💎 Premium status updated: $isPremium');
    } catch (e) {
      print('❌ Failed to update premium status: $e');
      rethrow;
    }
  }

  bool isPremiumUser() {
    try {
      return _premiumBox?.get('is_premium', defaultValue: false) ?? false;
    } catch (e) {
      print('❌ Failed to check premium status: $e');
      return false;
    }
  }

  DateTime? getPremiumActivatedDate() {
    try {
      final timestamp = _premiumBox?.get('premium_activated_at');
      return timestamp != null
          ? DateTime.fromMillisecondsSinceEpoch(timestamp)
          : null;
    } catch (e) {
      print('❌ Failed to get premium activation date: $e');
      return null;
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      await _cashBox?.clear();
      await _settingsBox?.clear();
      print('🧹 All data cleared');
    } catch (e) {
      print('❌ Failed to clear data: $e');
      rethrow;
    }
  }

  // Export data for backup
  Map<String, dynamic> exportData() {
    try {
      final entries = getAllCashEntries();
      final settings = Map<String, dynamic>.from(_settingsBox?.toMap() ?? {});

      return {
        'cash_entries': entries.map((e) => e.toJson()).toList(),
        'settings': settings,
        'exported_at': DateTime.now().toIso8601String(),
        'app_version': '1.0.0',
      };
    } catch (e) {
      print('❌ Failed to export data: $e');
      return {};
    }
  }

  // Close boxes
  Future<void> dispose() async {
    await _cashBox?.close();
    await _settingsBox?.close();
    await _premiumBox?.close();
  }
}
