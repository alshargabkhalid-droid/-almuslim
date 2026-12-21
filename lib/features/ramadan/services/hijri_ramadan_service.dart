
class HijriDateInfo {
  final int hDay;
  final int hMonth;
  final int hYear;
  final String longMonthName;

  const HijriDateInfo({
    required this.hDay,
    required this.hMonth,
    required this.hYear,
    required this.longMonthName,
  });
}

class HijriRamadanService {
  static const List<String> _months = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static HijriDateInfo getAdjustedHijriDate({
    int dayOffset = 0,
  }) {
    final date = DateTime.now().add(
      Duration(days: dayOffset),
    );

    final hijri = _gregorianToHijri(date);

    return HijriDateInfo(
      hDay: hijri.$1,
      hMonth: hijri.$2,
      hYear: hijri.$3,
      longMonthName: _months[hijri.$2 - 1],
    );
  }

  static bool isRamadan({
    int dayOffset = 0,
  }) {
    return getAdjustedHijriDate(
      dayOffset: dayOffset,
    ).hMonth == 9;
  }

  static int currentRamadanDay({
    int dayOffset = 0,
  }) {
    final hijri = getAdjustedHijriDate(
      dayOffset: dayOffset,
    );

    return hijri.hMonth == 9 ? hijri.hDay : 0;
  }

  static (int, int, int) _gregorianToHijri(DateTime date) {
    final jd = _julianDay(
      date.year,
      date.month,
      date.day,
    );

    final l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).floor();
    final l2 = l - 10631 * n + 354;

    final j = ((10985 - l2) / 5316).floor() *
            ((50 * l2) / 17719).floor() +
        ((l2 / 5670).floor()) *
            ((43 * l2) / 15238).floor();

    final l3 = l2 -
        ((30 - j) / 15).floor() *
            ((17719 * j) / 50).floor() -
        (j / 16).floor() *
            ((15238 * j) / 43).floor() +
        29;

    final month = ((24 * l3) / 709).floor();
    final day = l3 - ((709 * month) / 24).floor();
    final year = 30 * n + j - 30;

    return (day, month, year);
  }

  static int _julianDay(
    int year,
    int month,
    int day,
  ) {
    final a = ((14 - month) / 12).floor();
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;

    return day +
        ((153 * m + 2) / 5).floor() +
        365 * y +
        (y / 4).floor() -
        (y / 100).floor() +
        (y / 400).floor() -
        32045;
  }
}
