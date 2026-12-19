/// Latin digits everywhere. The owner rules forbid Arabic-Indic digits in the
/// UI, so numbers are formatted with this helper rather than a locale-aware
/// NumberFormat.
String lat(Object value) {
  final raw = value.toString();
  const arabic = '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';
  final buffer = StringBuffer();
  for (final unit in raw.runes) {
    final ch = String.fromCharCode(unit);
    final index = arabic.indexOf(ch);
    buffer.write(index >= 0 ? index.toString() : ch);
  }
  return buffer.toString();
}

const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _monthsShortEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _monthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// "18 December 2026" / "18 ديسمبر 2026". One date format for the whole app:
/// the log printed ISO and the trend table printed 20/12, in the same app.
String readableDate(DateTime date, String lang) =>
    '${lat(date.day)} ${_months(lang)[date.month - 1]} ${lat(date.year)}';

/// The same date short enough for a table column: "18 Dec" / "18 ديسمبر".
String shortDate(DateTime date, String lang) =>
    '${lat(date.day)} ${(lang == 'ar' ? _monthsAr : _monthsShortEn)[date.month - 1]}';

List<String> _months(String lang) => lang == 'ar' ? _monthsAr : _monthsEn;

/// A percentage as one left-to-right run. In a right-to-left line "2%" is
/// reordered so the sign lands on the wrong side of the number; the isolate
/// keeps it reading as it was written. Same for a signed or currency figure.
String ltrRun(String text) => '\u2066$text\u2069';

String percentLabel(num value) => ltrRun('${lat(value)}%');
