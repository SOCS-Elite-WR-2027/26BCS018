/// Formats numeric amounts into readable Indian Rupee strings (e.g. ₹1,250).
class CurrencyFormatter {
  CurrencyFormatter._();

  static String formatInr(num amount) {
    final rounded = amount.round();
    final isNegative = rounded < 0;
    final digits = rounded.abs().toString();

    if (digits.length <= 3) {
      return '${isNegative ? '-' : ''}₹$digits';
    }

    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];

    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.insert(0, remaining);
    }

    return '${isNegative ? '-' : ''}₹${groups.join(',')},$lastThree';
  }
}
