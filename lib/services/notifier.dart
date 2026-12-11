import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../config.dart';

class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    const init = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _p.initialize(init);
    final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await a?.requestNotificationsPermission();
    await a?.requestExactAlarmsPermission();
  }

  static NotificationDetails _details(bool fajr) {
    final useFajr = fajr && hasFajrAdhan;
    final custom = useFajr || hasAdhan;
    final raw = useFajr ? 'adhan_fajr' : 'adhan';
    return NotificationDetails(
      android: AndroidNotificationDetails(
        custom ? 'adhan_${raw}_v2' : 'adhan_default_v2',
        custom ? 'الأذان' : 'تنبيه الصلاة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: custom ? RawResourceAndroidNotificationSound(raw) : null,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      iOS: DarwinNotificationDetails(
        presentSound: true,
        sound: custom ? '$raw.caf' : null,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  /// يجدول إشعارات الصلوات المتبقية اليوم. times: {اسم الصلاة: "HH:mm"}
  static Future<void> schedule(Map<String, String> times) async {
    await _p.cancelAll();
    var id = 0;
    final now = DateTime.now();
    for (final e in times.entries) {
      final t = e.value.split(' ').first.split(':');
      final d = DateTime(now.year, now.month, now.day, int.parse(t[0]), int.parse(t[1]));
      if (d.isBefore(now)) continue;
      await _p.zonedSchedule(
        id++,
        'حان وقت صلاة ${e.key}',
        'حيّ على الصلاة، حيّ على الفلاح',
        tz.TZDateTime.from(d, tz.UTC),
        _details(e.key == 'الفجر'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
