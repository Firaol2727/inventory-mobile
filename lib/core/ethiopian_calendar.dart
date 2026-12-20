/// The Ethiopian calendar, used when Koo is in Amharic or Afaan Oromo.
///
/// Everything the app stores or sends stays Gregorian. This file only converts
/// for display and for the date pickers: a picker returns an ordinary
/// Gregorian [DateTime], so the API code never sees an Ethiopian date.
library;

/// Days from the Julian Day Number epoch to 1970-01-01.
const _unixEpochJdn = 2440588;

/// JDN just before 1 Meskerem, year 1 (the Amete Mihret epoch).
const _ethiopianEpochJdn = 1723856;

/// A date in the Ethiopian calendar: 12 months of 30 days, then Pagume with
/// 5 days (6 in a leap year, when the year divided by 4 leaves 3).
class EthiopianDate implements Comparable<EthiopianDate> {
  const EthiopianDate(this.year, this.month, this.day);

  final int year;

  /// 1 (Meskerem) to 13 (Pagume).
  final int month;
  final int day;

  /// The Ethiopian date of a Gregorian calendar day. Time of day is ignored.
  factory EthiopianDate.fromGregorian(DateTime date) {
    final days = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(1970)).inDays;
    final jdn = days + _unixEpochJdn;
    final r = (jdn - _ethiopianEpochJdn) % 1461;
    final n = r % 365 + 365 * (r ~/ 1460);
    return EthiopianDate(
      4 * ((jdn - _ethiopianEpochJdn) ~/ 1461) + r ~/ 365 - r ~/ 1460,
      n ~/ 30 + 1,
      n % 30 + 1,
    );
  }

  static bool isLeapYear(int year) => year % 4 == 3;

  static int daysInMonth(int year, int month) =>
      month < 13 ? 30 : (isLeapYear(year) ? 6 : 5);

  /// The same day as a Gregorian [DateTime] (local midnight), which is what
  /// the rest of the app and the API use.
  DateTime toGregorian() {
    final jdn =
        _ethiopianEpochJdn +
        365 +
        365 * (year - 1) +
        year ~/ 4 +
        30 * month +
        day -
        31;
    final utc = DateTime.utc(1970).add(Duration(days: jdn - _unixEpochJdn));
    return DateTime(utc.year, utc.month, utc.day);
  }

  @override
  int compareTo(EthiopianDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is EthiopianDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'EthiopianDate($year-$month-$day)';
}

/// Month names. Please have a native speaker review these before release.
const ethiopianMonthNames = <String, List<String>>{
  'am': [
    'መስከረም',
    'ጥቅምት',
    'ኅዳር',
    'ታኅሣሥ',
    'ጥር',
    'የካቲት',
    'መጋቢት',
    'ሚያዝያ',
    'ግንቦት',
    'ሰኔ',
    'ሐምሌ',
    'ነሐሴ',
    'ጳጉሜን',
  ],
  'om': [
    'Fuulbana',
    'Onkoloolessa',
    'Sadaasa',
    'Muddee',
    'Amajjii',
    'Guraandhala',
    'Bitootessa',
    'Ebla',
    'Caamsaa',
    'Waxabajjii',
    'Adooleessa',
    'Hagayya',
    'Qaammee',
  ],
};

/// Short month names for tight spaces such as chart axes.
const ethiopianMonthShortNames = <String, List<String>>{
  'am': [
    'መስከ',
    'ጥቅም',
    'ኅዳር',
    'ታኅሣ',
    'ጥር',
    'የካቲ',
    'መጋቢ',
    'ሚያዝ',
    'ግንቦ',
    'ሰኔ',
    'ሐምሌ',
    'ነሐሴ',
    'ጳጉሜ',
  ],
  'om': [
    'Ful',
    'Onk',
    'Sad',
    'Mud',
    'Ama',
    'Gur',
    'Bit',
    'Ebl',
    'Caa',
    'Wax',
    'Ado',
    'Hag',
    'Qaa',
  ],
};

/// Whether a language shows the Ethiopian calendar.
bool usesEthiopianCalendar(String languageCode) =>
    ethiopianMonthNames.containsKey(languageCode);

/// A Gregorian day inside the Ethiopian month that contains [date].
DateTime ethiopianMonthStart(DateTime date) {
  final e = EthiopianDate.fromGregorian(date);
  return EthiopianDate(e.year, e.month, 1).toGregorian();
}

/// First day of the Ethiopian month after the one containing [date].
DateTime ethiopianNextMonthStart(DateTime date) {
  final e = EthiopianDate.fromGregorian(date);
  return e.month == 13
      ? EthiopianDate(e.year + 1, 1, 1).toGregorian()
      : EthiopianDate(e.year, e.month + 1, 1).toGregorian();
}

/// First day of the Ethiopian month before the one containing [date].
DateTime ethiopianPreviousMonthStart(DateTime date) {
  final e = EthiopianDate.fromGregorian(date);
  return e.month == 1
      ? EthiopianDate(e.year - 1, 13, 1).toGregorian()
      : EthiopianDate(e.year, e.month - 1, 1).toGregorian();
}

/// 1 Meskerem of the Ethiopian year containing [date].
DateTime ethiopianYearStart(DateTime date) =>
    EthiopianDate(EthiopianDate.fromGregorian(date).year, 1, 1).toGregorian();
