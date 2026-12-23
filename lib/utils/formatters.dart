/// Number and money formatting without pulling in `intl`.
library;

/// Currency label used across the app. Change it here to switch currency.
const String kCurrencyCode = 'EGP';

/// Formats [value] with a thousands separator and [decimals] decimal places.
String formatAmount(double value, {int decimals = 2}) {
  final bool negative = value < 0;
  final String fixed = value.abs().toStringAsFixed(decimals);
  final List<String> segments = fixed.split('.');
  final String whole = segments.first;
  final StringBuffer grouped = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(whole[i]);
  }
  final String withDecimals =
      segments.length > 1 ? '$grouped.${segments[1]}' : '$grouped';
  return negative ? '-$withDecimals' : withDecimals;
}

/// Formats [value] as an amount plus the app currency, e.g. `1,250.00 EGP`.
String formatMoney(double value) => '${formatAmount(value)} $kCurrencyCode';

/// `12 units` / `1 unit`.
String formatUnits(int quantity) => quantity == 1 ? '1 unit' : '$quantity units';
