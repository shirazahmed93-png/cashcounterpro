// ignore_for_file: unused_field

import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _indianCurrencyFormat = NumberFormat.currency(
    locale: 'hi_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _indianCurrencyFormatWithDecimals =
      NumberFormat.currency(
    locale: 'hi_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _compactCurrencyFormat =
      NumberFormat.compactCurrency(
    locale: 'hi_IN',
    symbol: '₹',
    decimalDigits: 1,
  );

  static final NumberFormat _numberFormat = NumberFormat('#,##,###', 'hi_IN');

  /// Format currency in Indian format (₹1,23,456)
  static String formatCurrency(double amount, {bool showDecimals = false}) {
    if (showDecimals) {
      return _indianCurrencyFormatWithDecimals.format(amount);
    }
    return _indianCurrencyFormat.format(amount);
  }

  /// Format currency in compact format (₹1.2L, ₹1.5Cr)
  static String formatCompactCurrency(double amount) {
    if (amount >= 10000000) {
      // 1 Crore
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      // 1 Lakh
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      // 1 Thousand
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return formatCurrency(amount);
  }

  /// Format number without currency symbol
  static String formatNumber(int number) {
    return _numberFormat.format(number);
  }

  /// Format amount in words (Indian system)
  static String formatAmountInWords(double amount) {
    if (amount == 0) return 'Zero Rupees';

    int rupees = amount.floor();
    int paise = ((amount - rupees) * 100).round();

    String result = _convertToWords(rupees);
    if (result.isNotEmpty) {
      result += ' Rupee${rupees == 1 ? '' : 's'}';
    }

    if (paise > 0) {
      if (result.isNotEmpty) result += ' and ';
      result += '${_convertToWords(paise)} Paise';
    }

    return result;
  }

  /// Convert denomination count to readable format
  static String formatDenominationCount(int count, int denomination) {
    if (count == 0) return '';

    String unit = '';
    if (denomination >= 10) {
      unit = count == 1 ? 'note' : 'notes';
    } else {
      unit = count == 1 ? 'coin' : 'coins';
    }

    return '$count $unit of ₹$denomination';
  }

  /// Get percentage representation
  static String formatPercentage(double percentage, {int decimals = 1}) {
    return '${percentage.toStringAsFixed(decimals)}%';
  }

  /// Convert number to Indian words system
  static String _convertToWords(int number) {
    if (number == 0) return '';

    List<String> ones = [
      '',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen'
    ];

    List<String> tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety'
    ];

    String result = '';

    // Crores
    if (number >= 10000000) {
      int crores = number ~/ 10000000;
      result += '${_convertHundreds(crores)} Crore ';
      number %= 10000000;
    }

    // Lakhs
    if (number >= 100000) {
      int lakhs = number ~/ 100000;
      result += '${_convertHundreds(lakhs)} Lakh ';
      number %= 100000;
    }

    // Thousands
    if (number >= 1000) {
      int thousands = number ~/ 1000;
      result += '${_convertHundreds(thousands)} Thousand ';
      number %= 1000;
    }

    // Hundreds
    if (number >= 100) {
      int hundreds = number ~/ 100;
      result += '${ones[hundreds]} Hundred ';
      number %= 100;
    }

    // Tens and ones
    if (number >= 20) {
      int tensDigit = number ~/ 10;
      int onesDigit = number % 10;
      result += tens[tensDigit];
      if (onesDigit > 0) {
        result += ' ${ones[onesDigit]}';
      }
    } else if (number > 0) {
      result += ones[number];
    }

    return result.trim();
  }

  static String _convertHundreds(int number) {
    List<String> ones = [
      '',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen'
    ];

    List<String> tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety'
    ];

    String result = '';

    if (number >= 100) {
      result += '${ones[number ~/ 100]} Hundred ';
      number %= 100;
    }

    if (number >= 20) {
      result += tens[number ~/ 10];
      if (number % 10 > 0) {
        result += ' ${ones[number % 10]}';
      }
    } else if (number > 0) {
      result += ones[number];
    }

    return result.trim();
  }

  /// Format duration (for premium features)
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays == 1 ? '' : 's'}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours == 1 ? '' : 's'}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes == 1 ? '' : 's'}';
    } else {
      return '${duration.inSeconds} second${duration.inSeconds == 1 ? '' : 's'}';
    }
  }
}
