class HijriDate {
  final int year;
  final int month;
  final int day;

  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  String get monthNameAr => HijriService.monthNamesAr[month - 1];

  String formatLongAr() => '$day $monthNameAr $year هـ';

  String formatShortAr() => '$day / $month / $year هـ';
}

class IslamicEvent {
  final int month;
  final int day;
  final String titleAr;
  final String descriptionAr;

  const IslamicEvent({
    required this.month,
    required this.day,
    required this.titleAr,
    required this.descriptionAr,
  });
}

/// Pure-Dart Gregorian <-> Hijri converter (Kuwaiti tabular astronomical method)
/// with adjustable day offset (-2..+2) to match local moon sighting.
class HijriService {
  HijriService._();

  static const List<String> monthNamesAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الثاني',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> weekdayNamesAr = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> gregorianMonthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<IslamicEvent> events = [
    IslamicEvent(
      month: 1,
      day: 1,
      titleAr: 'رأس السنة الهجرية',
      descriptionAr: 'بداية العام الهجري الجديد',
    ),
    IslamicEvent(
      month: 1,
      day: 10,
      titleAr: 'يوم عاشوراء',
      descriptionAr: 'يُستحب صيامه وصيام تاسوعاء قبله',
    ),
    IslamicEvent(
      month: 3,
      day: 12,
      titleAr: 'المولد النبوي الشريف',
      descriptionAr: 'ذكرى ميلاد النبي محمد ﷺ',
    ),
    IslamicEvent(
      month: 7,
      day: 27,
      titleAr: 'ذكرى الإسراء والمعراج',
      descriptionAr: 'ليلة الإسراء بالرسول ﷺ إلى بيت المقدس والمعراج',
    ),
    IslamicEvent(
      month: 8,
      day: 15,
      titleAr: 'ليلة النصف من شعبان',
      descriptionAr: 'ليلة مباركة يُستعد فيها لقدوم شهر رمضان',
    ),
    IslamicEvent(
      month: 9,
      day: 1,
      titleAr: 'أول أيام شهر رمضان',
      descriptionAr: 'بداية شهر الصيام والقيام والقرآن',
    ),
    IslamicEvent(
      month: 9,
      day: 27,
      titleAr: 'ليلة القدر (المُتحراة)',
      descriptionAr: 'خيرٌ من ألف شهر — تُلتمس في العشر الأواخر',
    ),
    IslamicEvent(
      month: 10,
      day: 1,
      titleAr: 'عيد الفطر المبارك',
      descriptionAr: 'أول أيام شهر شوال ويوم الجائزة',
    ),
    IslamicEvent(
      month: 12,
      day: 9,
      titleAr: 'يوم عرفة',
      descriptionAr: 'خير الدعاء دعاء يوم عرفة، ويُستحب صيامه لغير الحاج',
    ),
    IslamicEvent(
      month: 12,
      day: 10,
      titleAr: 'عيد الأضحى المبارك',
      descriptionAr: 'يوم النحر وأول أيام عيد الأضحى',
    ),
  ];

  static HijriDate fromGregorian(DateTime date, {int offsetDays = 0}) {
    final adjusted = DateTime(date.year, date.month, date.day)
        .add(Duration(days: offsetDays));
    final jd = _gregorianToJulianDay(
      adjusted.year,
      adjusted.month,
      adjusted.day,
    );
    return _julianDayToHijri(jd);
  }

  static DateTime toGregorian(HijriDate hijri, {int offsetDays = 0}) {
    final jd = _hijriToJulianDay(hijri.year, hijri.month, hijri.day);
    return _julianDayToGregorian(jd).subtract(Duration(days: offsetDays));
  }

  static int daysInHijriMonth(int year, int month) {
    // Odd months have 30 days; even months 29; Dhu al-Hijjah 30 in leap years.
    if (month.isOdd) return 30;
    if (month == 12 && isHijriLeapYear(year)) return 30;
    return 29;
  }

  static bool isHijriLeapYear(int year) {
    return ((14 + 11 * year) % 30) < 11;
  }

  static String formatGregorianAr(DateTime date) {
    final weekday = weekdayNamesAr[date.weekday - 1];
    final month = gregorianMonthsAr[date.month - 1];
    return '$weekday، ${date.day} $month ${date.year}';
  }

  static List<IslamicEvent> eventsForMonth(int hijriMonth) {
    return events.where((e) => e.month == hijriMonth).toList();
  }

  static int _gregorianToJulianDay(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524;
  }

  static HijriDate _julianDayToHijri(int jd) {
    final l = jd - 1948440 + 10632;
    final n = ((l - 1) ~/ 10631);
    final l2 = l - 10631 * n + 354;
    final j = (((10985 - l2) ~/ 5316)) * (((50 * l2) ~/ 17719)) +
        ((l2 ~/ 5670)) * (((43 * l2) ~/ 15238));
    final l3 = l2 -
        (((30 - j) ~/ 15)) * (((17719 * j) ~/ 50)) -
        ((j ~/ 16)) * (((15238 * j) ~/ 43)) +
        29;
    final month = ((24 * l3) ~/ 709);
    final day = l3 - ((709 * month) ~/ 24);
    final year = 30 * n + j - 30;
    return HijriDate(
      year: year,
      month: month.clamp(1, 12),
      day: day.clamp(1, 30),
    );
  }

  static int _hijriToJulianDay(int year, int month, int day) {
    return ((11 * year + 3) ~/ 30) +
        354 * year +
        30 * month -
        ((month - 1) ~/ 2) +
        day +
        1948440 -
        385;
  }

  static DateTime _julianDayToGregorian(int jd) {
    final a = jd + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }
}
