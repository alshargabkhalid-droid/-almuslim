
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../prayer_times/services/prayer_calculation_service.dart';

class PrayerAlertConfig {
  final int id;
  final String prayerName;

  const PrayerAlertConfig({
    required this.id,
    required this.prayerName,
  });
}

class AdhanNotificationService {
  AdhanNotificationService._();

  static final AdhanNotificationService instance =
      AdhanNotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Aden'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _notifications.initialize(settings: settings);

    _initialized = true;
  }

  Future<void> checkAndRequestPermissions() async {
    await initialize();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    final ios = _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> scheduleDailyPrayers({
    required PrayerCalculationResult times,
    required List<PrayerAlertConfig> configs,
  }) async {
    await initialize();

    final prayerTimes = <int, DateTime>{
      1: times.fajr,
      2: times.dhuhr,
      3: times.asr,
      4: times.maghrib,
      5: times.isha,
    };

    for (final config in configs) {
      final prayerTime = prayerTimes[config.id];

      if (prayerTime == null) continue;

      var scheduledTime = tz.TZDateTime(
        tz.local,
        prayerTime.year,
        prayerTime.month,
        prayerTime.day,
        prayerTime.hour,
        prayerTime.minute,
      );

      final now = tz.TZDateTime.now(tz.local);

      if (!scheduledTime.isAfter(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        id: config.id,
        title: 'حان وقت صلاة ${config.prayerName}',
        body: 'حي على الصلاة، حي على الفلاح',
        scheduledDate: scheduledTime,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_alerts',
            'تنبيهات الصلاة',
            channelDescription: 'تنبيهات مواقيت الصلوات الخمس',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
