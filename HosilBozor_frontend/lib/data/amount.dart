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

  /// Reads what a person typed, such as `1 500` or `0,5`. Null if it is not a positive number.
  static Amount? parse(String text) {
    final value = num.tryParse(text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
    return value == null || !value.isFinite || value <= 0 || value > 9999999999 ? null : Amount.of(value);
  }

  /// `5 500` or `0,5`, with spaces that never break across lines.
  String get text {
    final whole = (hundredths ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '\u00A0');
    final rest = (hundredths % 100).toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '');
    return rest.isEmpty ? whole : '$whole,$rest';
  }
}
