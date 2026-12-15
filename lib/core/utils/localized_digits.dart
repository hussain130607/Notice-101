const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Converts ASCII digits to Bangla digits when [languageCode] is `bn`, so
/// counts and times read naturally ("৩টি", "২ ঘণ্টা আগে").
String localizeDigits(Object value, String languageCode) {
  final text = value.toString();
  if (languageCode != 'bn') return text;
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    final digit = int.tryParse(ch);
    buffer.write(digit == null ? ch : _bnDigits[digit]);
  }
  return buffer.toString();
}
