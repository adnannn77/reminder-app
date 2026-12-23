import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
      print('[NotificationService] Timezone set to: ${timeZoneInfo.identifier}');
    } catch (e) {
      print('[NotificationService] Error setting local timezone: $e');
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
        print('[NotificationService] Fallback timezone: Asia/Jakarta');
      } catch (_) {
        print('[NotificationService] Could not set fallback timezone');
      }
    }

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: null,
    );

    final result = await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) async {
        print('[NotificationService] Notification tapped: ${notificationResponse.payload}');
      },
    );
    print('[NotificationService] Initialized: $result');
    _isInitialized = true;
  }

  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final notifGranted = await androidImplementation.requestNotificationsPermission();
      final alarmGranted = await androidImplementation.requestExactAlarmsPermission();
      print('[NotificationService] Notification permission: $notifGranted, Exact alarm: $alarmGranted');
    }
  }

  Future<void> showNow({
    required String title,
    required String body,
  }) async {
    await _notificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'Reminders',
          channelDescription: 'Channel for Reminder notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
      ),
    );
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final now = DateTime.now();

    print('[NotificationService] Scheduling: "$title"');
    print('[NotificationService] Scheduled for: $scheduledDate');
    print('[NotificationService] Current time:  $now');

    if (scheduledDate.isBefore(now)) {
      print('[NotificationService] SKIPPED â€” scheduled date is in the past');
      return;
    }

    final Duration delay = scheduledDate.difference(now);
    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.now(tz.local).add(delay);

    print('[NotificationService] TZ scheduled: $tzScheduledDate (delay: ${delay.inSeconds}s)');

    try {
      await _notificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzScheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_channel',
            'Reminders',
            channelDescription: 'Channel for Reminder notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      print('[NotificationService] âœ… Notification scheduled successfully (id: $id)');
    } catch (e) {
      print('[NotificationService] âŒ Failed to schedule: $e');
      rethrow;
    }
  }
}
