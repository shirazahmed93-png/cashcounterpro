import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

part 'cash_entry.g.dart';

@HiveType(typeId: 0)
class CashEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final Map<int, int> denominations;

  @HiveField(3)
  final double totalAmount;

  @HiveField(4)
  final int totalNotes;

  @HiveField(5)
  final int totalCoins;

  @HiveField(6)
  final String? title;

  @HiveField(7)
  final String? description;

  CashEntry({
    required this.id,
    required this.timestamp,
    required this.denominations,
    required this.totalAmount,
    required this.totalNotes,
    required this.totalCoins,
    this.title,
    this.description,
  });

  factory CashEntry.fromDenominations(Map<int, int> denominations,
      {String? title, String? description}) {
    double total = 0;
    int notes = 0;
    int coins = 0;

    denominations.forEach((denom, count) {
      total += denom * count;
      if (denom >= 10) {
        notes += count;
      } else {
        coins += count;
      }
    });

    return CashEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      denominations: Map.from(denominations),
      totalAmount: total,
      totalNotes: notes,
      totalCoins: coins,
      title: title,
      description: description,
    );
  }

  String get formattedDate =>
      DateFormat('dd MMM yyyy, hh:mm a').format(timestamp);

  String get formattedAmount =>
      '₹${NumberFormat('#,##,###.##').format(totalAmount)}';

  String get summary {
    if (totalNotes > 0 && totalCoins > 0) {
      return '$totalNotes notes, $totalCoins coins';
    } else if (totalNotes > 0) {
      return '$totalNotes notes';
    } else if (totalCoins > 0) {
      return '$totalCoins coins';
    }
    return 'Empty';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'denominations': denominations,
      'totalAmount': totalAmount,
      'totalNotes': totalNotes,
      'totalCoins': totalCoins,
      'title': title,
      'description': description,
      'formattedDate': formattedDate,
      'formattedAmount': formattedAmount,
      'summary': summary,
    };
  }

  @override
  String toString() {
    return 'CashEntry(id: $id, total: ₹$totalAmount, notes: $totalNotes, coins: $totalCoins)';
  }
}
