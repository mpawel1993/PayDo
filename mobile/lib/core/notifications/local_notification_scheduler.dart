import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'notification_scheduler.dart';

/// ADAPTER: flutter_local_notifications -> NotificationScheduler.
/// One instance per feature channel; it owns the plugin ids [idBase]..[idBase] + [idRange) and leaves the other channels alone.
final class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler({
    required this.channelId,
    required this.channelName,
    required this.idBase,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const idRange = 100000;

  final String channelId;
  final String channelName;
  final int idBase;
  final FlutterLocalNotificationsPlugin _plugin;
  static Future<void>? _initialization;

  Future<void> _initialize() => _initialization ??= () async {
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
    } on Object {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }();

  @override
  Future<void> replaceAll(List<ScheduledNotification> notifications) async {
    await _initialize();
    bool owned(int? id) => id != null && id >= idBase && id < idBase + idRange;
    final ids = {
      for (final p in await _plugin.pendingNotificationRequests())
        if (owned(p.id)) p.id,
      for (final a in await _plugin.getActiveNotifications())
        if (owned(a.id)) a.id!,
    };
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(channelId, channelName, importance: Importance.high, priority: Priority.high),
      iOS: const DarwinNotificationDetails(),
    );
    for (final n in notifications) {
      await _plugin.zonedSchedule(
        id: idBase + n.id,
        title: n.title,
        body: n.body,
        scheduledDate: tz.TZDateTime.from(n.at, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
