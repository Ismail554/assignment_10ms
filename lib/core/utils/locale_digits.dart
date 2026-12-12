/// Converts ASCII digits to the digits of [languageCode] (only Bangla for now).
String localizeDigits(String input, String languageCode) {
  if (languageCode != 'bn') return input;
  const bangla = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  final buffer = StringBuffer();
  for (final unit in input.codeUnits) {
    final digit = unit - 0x30;
    buffer.write(digit >= 0 && digit <= 9 ? bangla[digit] : String.fromCharCode(unit));
  }
  return buffer.toString();
}
