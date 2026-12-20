import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/ethiopian_calendar.dart';

EthiopianDate _e(int y, int m, int d) => EthiopianDate(y, m, d);

void main() {
  group('Gregorian to Ethiopian', () {
    test('new year is 11 September, or 12 September after a leap year', () {
      expect(EthiopianDate.fromGregorian(DateTime(2025, 9, 11)), _e(2018, 1, 1));
      expect(EthiopianDate.fromGregorian(DateTime(2025, 9, 10)), _e(2017, 13, 5));
      expect(EthiopianDate.fromGregorian(DateTime(2026, 9, 11)), _e(2019, 1, 1));
      // 2019 is a leap year, so it ends with a 6th day of Pagume.
      expect(EthiopianDate.fromGregorian(DateTime(2027, 9, 11)), _e(2019, 13, 6));
      expect(EthiopianDate.fromGregorian(DateTime(2027, 9, 12)), _e(2020, 1, 1));
      // 2015 was a leap year too.
      expect(EthiopianDate.fromGregorian(DateTime(2023, 9, 12)), _e(2016, 1, 1));
    });

    test('ordinary days', () {
      expect(EthiopianDate.fromGregorian(DateTime(2026, 12, 19)), _e(2019, 4, 10));
      expect(EthiopianDate.fromGregorian(DateTime(2026, 12, 10)), _e(2019, 4, 1));
      expect(EthiopianDate.fromGregorian(DateTime(2026, 12, 9)), _e(2019, 3, 30));
      // Ethiopian Christmas (Genna) is 29 Tahsas, which is 7 January.
      expect(EthiopianDate.fromGregorian(DateTime(2026, 1, 7)), _e(2018, 4, 29));
      // Timkat (Epiphany) is 11 Tir, which is 19 January.
      expect(EthiopianDate.fromGregorian(DateTime(2026, 1, 19)), _e(2018, 5, 11));
    });

    test('time of day does not change the date', () {
      expect(
        EthiopianDate.fromGregorian(DateTime(2026, 12, 19, 23, 59)),
        _e(2019, 4, 10),
      );
      expect(
        EthiopianDate.fromGregorian(DateTime(2026, 12, 19, 0, 1)),
        _e(2019, 4, 10),
      );
    });
  });

  group('Ethiopian to Gregorian', () {
    test('known dates', () {
      expect(_e(2018, 1, 1).toGregorian(), DateTime(2025, 9, 11));
      expect(_e(2019, 4, 10).toGregorian(), DateTime(2026, 12, 19));
      expect(_e(2019, 13, 6).toGregorian(), DateTime(2027, 9, 11));
      expect(_e(2020, 1, 1).toGregorian(), DateTime(2027, 9, 12));
    });

    test('is local midnight, ready to send to the API as a Gregorian date', () {
      final date = _e(2019, 4, 10).toGregorian();
      expect(date.isUtc, isFalse);
      expect((date.hour, date.minute, date.second), (0, 0, 0));
    });
  });

  test('every day from 2010 to 2035 survives a round trip', () {
    var day = DateTime(2010);
    final end = DateTime(2035);
    while (day.isBefore(end)) {
      final back = EthiopianDate.fromGregorian(day).toGregorian();
      expect(back, day, reason: '$day');
      day = DateTime(day.year, day.month, day.day + 1);
    }
  });

  test('months have 30 days and Pagume 5 or 6', () {
    expect(EthiopianDate.daysInMonth(2019, 4), 30);
    expect(EthiopianDate.daysInMonth(2018, 13), 5);
    expect(EthiopianDate.daysInMonth(2019, 13), 6);
    // Consecutive days never skip or repeat an Ethiopian date.
    var previous = EthiopianDate.fromGregorian(DateTime(2026, 8, 25));
    for (var i = 1; i <= 40; i++) {
      final next = EthiopianDate.fromGregorian(DateTime(2026, 8, 25 + i));
      final sameMonth = next.year == previous.year && next.month == previous.month;
      if (sameMonth) {
        expect(next.day, previous.day + 1);
      } else {
        expect(next.day, 1);
        expect(
          previous.day,
          EthiopianDate.daysInMonth(previous.year, previous.month),
        );
      }
      previous = next;
    }
  });

  test('month boundaries', () {
    // 19 December 2026 is in Tahsas 2019 (10 Dec to 8 Jan).
    final day = DateTime(2026, 12, 19);
    expect(ethiopianMonthStart(day), DateTime(2026, 12, 10));
    expect(ethiopianNextMonthStart(day), DateTime(2027, 1, 9));
    expect(ethiopianPreviousMonthStart(day), DateTime(2026, 11, 10));
    expect(ethiopianYearStart(day), DateTime(2026, 9, 11));
    // Nehase ends on 5 September 2027 and Pagume runs 6 to 11 September.
    expect(ethiopianNextMonthStart(DateTime(2027, 9, 5)), DateTime(2027, 9, 6));
    // Pagume rolls into the next year.
    expect(ethiopianNextMonthStart(DateTime(2027, 9, 8)), DateTime(2027, 9, 12));
    expect(ethiopianPreviousMonthStart(DateTime(2027, 9, 12)), DateTime(2027, 9, 6));
    // And the first month looks back into Pagume of the year before.
    expect(ethiopianPreviousMonthStart(DateTime(2026, 9, 20)), DateTime(2026, 9, 6));
  });

  test('only Amharic and Afaan Oromo use the Ethiopian calendar', () {
    expect(usesEthiopianCalendar('am'), isTrue);
    expect(usesEthiopianCalendar('om'), isTrue);
    expect(usesEthiopianCalendar('en'), isFalse);
    expect(ethiopianMonthNames['am']!.length, 13);
    expect(ethiopianMonthNames['om']!.length, 13);
    expect(ethiopianMonthShortNames['am']!.length, 13);
    expect(ethiopianMonthShortNames['om']!.length, 13);
  });
}
