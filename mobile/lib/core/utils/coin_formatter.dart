/// Formats a coin amount with narrow-space thousands grouping: 2450 -> "2 450".
String formatCoins(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    buffer.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      buffer.write('\u00A0');
    }
  }
  return amount.isNegative ? '\u2212$buffer' : buffer.toString();
}
