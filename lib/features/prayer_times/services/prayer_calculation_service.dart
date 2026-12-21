
import 'package:adhan_dart/adhan_dart.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class PrayerCalculationResult {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final String methodLabel;
  final String madhabLabel;

  const PrayerCalculationResult({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.methodLabel,
    required this.madhabLabel,
  });
}

class PrayerCalculationService {
  static const String timezoneName = 'Asia/Aden';

  static void initTimezone() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(timezoneName));
  }

  static PrayerCalculationResult calculate({
    required double latitude,
    required double longitude,
    required DateTime date,
  }) {
    final location = tz.getLocation(timezoneName);

    final localDate = tz.TZDateTime(
      location,
      date.year,
      date.month,
      date.day,
    );

    final coordinates = Coordinates(latitude, longitude);

    final params =
        CalculationMethodParameters.muslimWorldLeague()
          ..madhab = Madhab.shafi;

    final prayerTimes = PrayerTimes(
      coordinates: coordinates,
      date: localDate,
      calculationParameters: params,
    );

    return PrayerCalculationResult(
      fajr: tz.TZDateTime.from(prayerTimes.fajr, location),
      sunrise: tz.TZDateTime.from(prayerTimes.sunrise, location),
      dhuhr: tz.TZDateTime.from(prayerTimes.dhuhr, location),
      asr: tz.TZDateTime.from(prayerTimes.asr, location),
      maghrib: tz.TZDateTime.from(prayerTimes.maghrib, location),
      isha: tz.TZDateTime.from(prayerTimes.isha, location),
      methodLabel: 'رابطة العالم الإسلامي',
      madhabLabel: 'الشافعي',
    );
  }
}
