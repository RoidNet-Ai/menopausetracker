import 'package:flutter_test/flutter_test.dart';
import 'package:menopausetracker/core/l10n/arabic.dart';
import 'package:menopausetracker/core/l10n/arabic_counts.dart';

void main() {
  test('Arabic counts agree with the number', () {
    String day(int n) => countWithUnit(
          n,
          'ar',
          one: 'يوم واحد',
          two: 'يومان',
          few: 'أيام',
          many: 'يومًا',
          singular: 'day',
          plural: 'days',
        );
    expect(day(1), 'يوم واحد');
    expect(day(2), 'يومان');
    expect(day(3), '3 أيام');
    expect(day(10), '10 أيام');
    expect(day(11), '11 يومًا');
    expect(day(14), '14 يومًا');
    expect(day(99), '99 يومًا');
    expect(day(100), '100 يومًا');
  });

  test('Arabic ordinals are words, not digits', () {
    expect(arOrdinal(1), 'الأول');
    expect(arOrdinal(3), 'الثالث');
    expect(arOrdinal(10), 'العاشر');
    expect(arOrdinal(12), 'الثاني عشر');
  });

  test('English counts only need a singular and a plural', () {
    String day(int n) => countWithUnit(
          n,
          'en',
          one: 'يوم واحد',
          two: 'يومان',
          few: 'أيام',
          many: 'يومًا',
          singular: 'day',
          plural: 'days',
        );
    expect(day(1), '1 day');
    expect(day(2), '2 days');
    expect(day(11), '11 days');
  });

  test('logged-days and streak titles agree with the number', () {
    expect(arabicLoggedDays(0), 'لا أيام مسجلة بعد');
    expect(arabicLoggedDays(1), 'يوم واحد مسجل');
    expect(arabicLoggedDays(2), 'يومان مسجلان');
    expect(arabicLoggedDays(3), 'ثلاثة أيام مسجلة');
    expect(arabicLoggedDays(11), '11 يوماً مسجلاً');
    expect(arabicStreakDays(0), 'ابدئي سلسلتك اليوم');
    expect(arabicStreakDays(1), 'سلسلة يوم واحد');
    expect(arabicStreakDays(2), 'سلسلة يومين');
    expect(arabicStreakDays(5), 'سلسلة خمسة أيام');
    expect(arabicStreakDays(14), 'سلسلة 14 يوماً');
  });
}
