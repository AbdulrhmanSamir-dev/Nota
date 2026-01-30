// lib/services/local_notif_service.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nota/main.dart'; // عشان نستخدم navigatorKey
import 'package:nota/services/notification_dialog_helper.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static String? selectedSound;

  static Future<void> loadSelectedSound() async {
    final prefs = await SharedPreferences.getInstance();
    selectedSound = prefs.getString('notification_sound') ?? 'nota';
  }

  static Future<void> setSelectedSound(String sound) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notification_sound', sound);
    selectedSound = sound;
  }

  /// onTap: الآن يتوقع payload بصيغة JSON ويحتوي على:
  /// { "t": title, "b": body, "img": imageUrl, "nid": notificationId(int), "docId": docId(String?) }
  static void onTap(NotificationResponse notificationResponse) async {
    final payload = notificationResponse.payload ?? '';
    String title = tr('note_title');
    String body = tr('note_content');
    String imageUrl = '';
    int? nid;
    String? docId;

    if (payload.isNotEmpty) {
      try {
        final data = jsonDecode(payload);
        title = data['t'] ?? title;
        body = data['b'] ?? body;
        imageUrl = data['img'] ?? '';
        nid = data['nid'];
        docId = data['docId'];
      } catch (_) {
        // fallback - in case payload was legacy string
        final parts = payload.split('|||');
        title = parts.isNotEmpty ? parts[0] : title;
        body = parts.length > 1 ? parts[1] : body;
        imageUrl = parts.length > 2 ? parts[2] : '';
      }
    }

    final context = navigatorKey.currentContext;
    if (context != null) {
      // لو الصورة مش متوفرة بالـ payload لكن عندنا docId نقدر نحاول نجيب الصورة من Firestore
      if ((imageUrl == null || imageUrl.isEmpty) && docId != null) {
        try {
          // هنا نفترض أنّ هيكل الملاحظة داخل users/*/categories/*/notes/* صعب الوصول له بدون userId و categoryId.
          // لذلك إذا أردت استرجاع الصورة من Firestore تلقائياً، يجب أن تحفظ docPath كامل أو (userId + categoryId + docId).
          // لكن حتى لو ماكانش، سنعرض الـ dialog بدون صورة لأن النص (title/body) موجود.
          NotificationDialogHelper.showNotificationDialog(
            context,
            title: title,
            body: body,
            imageUrl: '',
          );
        } catch (e) {
          log('Failed to fetch image by docId: $e');
          NotificationDialogHelper.showNotificationDialog(
            context,
            title: title,
            body: body,
            imageUrl: '',
          );
        }
      } else {
        NotificationDialogHelper.showNotificationDialog(
          context,
          title: title,
          body: body,
          imageUrl: imageUrl,
        );
      }
    } else {
      log('❌ Context not available when tapping notification');
    }
  }

  static Future<void> initialize() async {
    await loadSelectedSound();
    // timezone
    tz.initializeTimeZones();
    final tzInfo = await FlutterTimezone.getLocalTimezone();
    final zoneId = tzInfo.identifier;
    final location = tz.getLocation(zoneId);
    tz.setLocalLocation(location);
    log('TZ initialized with zone: $zoneId');

    // init plugin
    const androidInit = AndroidInitializationSettings('@drawable/app_icon');
    const init = InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(
      init,
      onDidReceiveNotificationResponse: onTap,
      onDidReceiveBackgroundNotificationResponse: onTap,
    );

    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final notifGranted = await androidPlugin?.requestNotificationsPermission();
    log('POST_NOTIFICATIONS granted: $notifGranted');

    final exactGranted = await androidPlugin?.requestExactAlarmsPermission();
    log('SCHEDULE_EXACT_ALARM granted: $exactGranted');
  }

  /// الآن نقبل docId (Firestore document id) ليكون ضمن payload
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    String? imageUrl,
    required DateTime scheduledTime,
    String? docId, // NEW - firestore doc id to include in payload
  }) async {
    final sound = selectedSound ?? 'nota';
    final channelId = 'notes_channel_$sound';
    final channelName = 'Notes Reminders ($sound)';
    final payloadMap = jsonEncode({
      't': title,
      'b': body,
      'img': imageUrl ?? '',
      'nid': id,
      'docId': docId ?? '',
    });

    // Defensive cancel to avoid duplicates if same id exists
    try {
      await _notificationsPlugin.cancel(id);
    } catch (e) {
      log('Failed to pre-cancel notification $id: $e');
    }

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'تنبيهات الملاحظات',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound(sound),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payloadMap,
    );
    log('One-shot scheduled (id=$id) at: $scheduledTime with docId: $docId');
  }

  static Future<void> scheduleDailyReminder() async {
    await cancelDailyNotification();

    final now = tz.TZDateTime.now(tz.local);
    final scheduled = await _nextInstanceOfDailyAt();
    final sound = selectedSound ?? 'nota';

    await _notificationsPlugin.zonedSchedule(
      999,
      tr('daily_reminder_title'),
      tr('daily_reminder_content'),
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder_channel',
          'Daily Reminder',
          channelDescription: 'تذكير يومي لاستخدام التطبيق',
          importance: Importance.max,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound(sound),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    log('Daily scheduled at: $scheduled');
  }

  static Future<tz.TZDateTime> _nextInstanceOfDailyAt() async {
    final tzInfo = await FlutterTimezone.getLocalTimezone();
    final zoneId = tzInfo.identifier;
    final location = tz.getLocation(zoneId);
    final now = tz.TZDateTime.now(location);

    // وقت الإشعار اليومي: 9 صباحًا
    var scheduled = tz.TZDateTime(location, now.year, now.month, now.day, 9);

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    log('Zone: $zoneId | Now: $now | Scheduled: $scheduled');
    return scheduled;
  }

  static Future<void> cancelNotificationById(int id) async {
    try {
      await _notificationsPlugin.cancel(id);
      log('Notification $id cancelled.');
    } catch (e) {
      log('Failed to cancel $id: $e');
    }
  }

  static Future<void> cancelDailyNotification() async {
    await _notificationsPlugin.cancel(999);
    await _notificationsPlugin.cancel(998);
  }

  static Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      log('✅ All notifications cancelled successfully.');
    } catch (e) {
      log('❌ Failed to cancel all notifications: $e');
    }
  }
}
