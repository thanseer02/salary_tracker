/// Formats and parses integer paise amounts using Indian digit grouping.
class CurrencyFormatter {
  const CurrencyFormatter._();

  static const String symbol = '₹';

  /// Converts whole rupees (e.g. from user input) to integer paise.
  static int rupeesToPaise(num rupees) => (rupees * 100).round();

  /// Parses a user-entered rupee string (with optional commas/spaces) to paise.
  static int? tryParseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[,\s₹Rs]'), '').trim();
    if (cleaned.isEmpty) return 0;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed < 0) return null;
    return rupeesToPaise(parsed);
  }

  /// Formats integer paise as Indian-grouped currency, e.g. `₹25,000` or `₹1,25,000.50`.
  static String formatPaise(int paise, {bool showSymbol = true}) {
    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final wholeRupees = absPaise ~/ 100;
    final remPaise = absPaise % 100;

    final grouped = _formatIndianInt(wholeRupees);
    final fraction = remPaise == 0 ? '' : '.${remPaise.toString().padLeft(2, '0')}';
    final prefix = '${isNegative ? '-' : ''}${showSymbol ? symbol : ''}';
    return '$prefix$grouped$fraction';
  }

  /// Formats integer rupees (for text field initial values) without symbol.
  static String formatPaiseForInput(int paise) {
    if (paise == 0) return '';
    final wholeRupees = paise ~/ 100;
    final remPaise = paise % 100;
    if (remPaise == 0) return wholeRupees.toString();
    return '$wholeRupees.${remPaise.toString().padLeft(2, '0')}';
  }

  static String _formatIndianInt(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;

    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      groups.insert(0, rest);
    }
    return '${groups.join(',')},$lastThree';
  }
}
