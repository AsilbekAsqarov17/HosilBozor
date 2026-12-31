/// Kilograms or so‘m with two decimals, held in hundredths so that totals are exact.
extension type const Amount(int hundredths) {
  Amount.of(num value) : this((value * 100).round());

  Amount operator +(Amount other) => Amount(hundredths + other.hundredths);
  Amount operator -(Amount other) => Amount(hundredths - other.hundredths);
  bool operator <(Amount other) => hundredths < other.hundredths;
  bool operator >(Amount other) => hundredths > other.hundredths;

  /// Price per kg times kilograms.
  Amount times(Amount kilograms) => Amount((hundredths * kilograms.hundredths / 100).round());

  num toJson() => hundredths % 100 == 0 ? hundredths ~/ 100 : hundredths / 100;

  /// Reads what a person typed, such as `1 500` or `0,5`. Null if it is not a positive number, or [zero] if allowed.
  static Amount? parse(String text, {bool zero = false}) {
    final value = num.tryParse(text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
    if (value == null || !value.isFinite || value < 0 || value > 9999999999) return null;
    final amount = Amount.of(value);
    return amount.hundredths == 0 && !zero ? null : amount;
  }

  /// `5 500` or `0,5`, with spaces that never break across lines.
  String get text {
    final whole = (hundredths ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '\u00A0');
    final rest = (hundredths % 100).toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '');
    return rest.isEmpty ? whole : '$whole,$rest';
  }
}
