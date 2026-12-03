import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/alarms/alarm_plan.dart';
import '../../domain/awrad/wird.dart';

/// What a reminder carries so a tap can open the right screen.
class AlarmPayload {
  const AlarmPayload({required this.wirdId, required this.title, required this.body, required this.style});

  final String wirdId;
  final String title;
  final String body;
  final AlarmStyle style;

  String encode() => jsonEncode({'w': wirdId, 't': title, 'b': body, 's': style.name});

  static AlarmPayload? decode(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      final j = jsonDecode(s) as Map<String, Object?>;
      return AlarmPayload(
        wirdId: j['w']! as String,
        title: j['t'] as String? ?? '',
        body: j['b'] as String? ?? '',
        style: AlarmStyle.values.asNameMap()[j['s']] ?? AlarmStyle.notification,
      );
    } on FormatException {
      return null;
    }
  }
}

/// How the user reacted to a reminder.
enum AlarmAction {
  /// Tapped the notification, or the full-screen alarm opened the app.
  opened,

  /// Pressed "Answer".
  answered,

  /// Pressed "Later".
  snoozed,
}

typedef AlarmResponseHandler = void Function(AlarmPayload payload, AlarmAction action);

/// Schedules wird reminders with the operating system.
abstract interface class AlarmScheduler {
  /// Prepares the plugin. Returns the reminder that launched the app, and
  /// how, if the app was launched by one.
  Future<(AlarmPayload, AlarmAction)?> init(AlarmResponseHandler onResponse);

  /// Asks for what [style] needs. Returns false if the user refused.
  Future<bool> requestPermissions(AlarmStyle style);

  /// Whether a call-style alarm can fill the screen over the lock screen.
  /// Android 14 turns this off unless the user allows it.
  Future<bool> canRingFullScreen();

  /// Opens the system page where the user allows full-screen alarms.
  Future<void> openFullScreenSettings();

  /// Sounds at each change of an interval timer, so it is heard with the
  /// screen off. Replaces any cues already set.
  Future<void> scheduleCues(List<({DateTime at, String title, String body})> cues);
  Future<void> cancelCues();

  /// Replaces every scheduled reminder with [alarms] (snoozes are kept).
  Future<void> replaceAll(List<PlannedAlarm> alarms, String Function(PlannedAlarm) bodyFor);

  /// Rings again in [delay].
  Future<void> snooze(AlarmPayload payload, {Duration delay});

  /// A reminder a few seconds from now, so the user can see how it looks.
  Future<void> preview(AlarmPayload payload);

  /// Silences reminders that are showing now. A call-style alarm rings until
  /// its notification goes, so answering in the app must remove it.
  Future<void> dismissShown();
}

class LocalNotificationsScheduler implements AlarmScheduler {
  LocalNotificationsScheduler([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const answerAction = 'answer';
  static const snoozeAction = 'snooze';
  static const _category = 'wird';

  /// Drawable for the status-bar icon. Kept in release builds by
  /// `res/raw/keep.xml`, since only this name refers to it.
  static const notificationIcon = 'ic_stat_athar';

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<(AlarmPayload, AlarmAction)?> init(AlarmResponseHandler onResponse) async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings(notificationIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
          notificationCategories: [
            DarwinNotificationCategory(_category, actions: [
              // Titles are fixed when the category registers; Arabic is the app's default.
              DarwinNotificationAction.plain(answerAction, 'أجب',
                  options: {DarwinNotificationActionOption.foreground}),
              DarwinNotificationAction.plain(snoozeAction, 'لاحقاً'),
            ]),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _dispatch(r, onResponse),
      onDidReceiveBackgroundNotificationResponse: onBackgroundAlarmResponse,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      final r = launch!.notificationResponse;
      final p = AlarmPayload.decode(r?.payload);
      if (p == null) return null;
      return (p, r?.actionId == answerAction ? AlarmAction.answered : AlarmAction.opened);
    }
    return null;
  }

  void _dispatch(NotificationResponse r, AlarmResponseHandler onResponse) {
    final p = AlarmPayload.decode(r.payload);
    if (p == null) return;
    switch (r.actionId) {
      case snoozeAction:
        snooze(p);
        onResponse(p, AlarmAction.snoozed);
      case answerAction:
        dismissShown();
        onResponse(p, AlarmAction.answered);
      default:
        onResponse(p, AlarmAction.opened);
    }
  }

  static const _native = MethodChannel('athar/alarms');

  @override
  Future<bool> canRingFullScreen() async {
    if (_android == null) return true;
    try {
      return await _native.invokeMethod<bool>('canRingFullScreen') ?? true;
    } on PlatformException {
      return true;
    }
  }

  @override
  Future<void> openFullScreenSettings() async {
    if (_android == null) return;
    try {
      await _native.invokeMethod<void>('openFullScreenSettings');
    } on PlatformException {
      await _android!.requestFullScreenIntentPermission();
    }
  }

  @override
  Future<bool> requestPermissions(AlarmStyle style) async {
    if (style == AlarmStyle.none) return true;
    final android = _android;
    if (android != null) {
      final notify = await android.requestNotificationsPermission() ?? true;
      if (!(await android.canScheduleExactNotifications() ?? true)) {
        await android.requestExactAlarmsPermission();
      }
      if (style == AlarmStyle.call) await android.requestFullScreenIntentPermission();
      return notify;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true, badge: true) ?? true;
  }

  @override
  Future<void> replaceAll(List<PlannedAlarm> alarms, String Function(PlannedAlarm) bodyFor) async {
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.id < snoozeId(0)) await _plugin.cancel(id: p.id);
    }
    for (final a in alarms) {
      final payload = AlarmPayload(wirdId: a.wird.id, title: a.wird.title, body: bodyFor(a), style: a.style);
      await _schedule(a.id, a.at, payload);
    }
  }

  /// Interval timer cues use ids from here, apart from reminders and snoozes.
  static const _cueBase = 2000000000;
  static const _maxCues = 60;

  /// The cues ring with the phone's alarm tone, repeating for a few seconds,
  /// rather than the short notification sound. Android fixes a channel's
  /// sound when it is created, so this is a new channel; the first one,
  /// with the notification sound, is removed.
  static const _cueChannel = 'interval_ring';
  static const _oldCueChannel = 'interval_timer';
  static const _cueRing = Duration(seconds: 4);
  var _oldCueChannelGone = false;

  @override
  Future<void> scheduleCues(List<({DateTime at, String title, String body})> cues) async {
    await cancelCues();
    if (!_oldCueChannelGone) {
      _oldCueChannelGone = true;
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.deleteNotificationChannel(channelId: _oldCueChannel);
    }
    for (final (i, c) in cues.take(_maxCues).indexed) {
      await _plugin.zonedSchedule(
        id: _cueBase + i,
        scheduledDate: tz.TZDateTime.from(c.at.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _cueChannel,
            'المؤقت',
            channelDescription: 'يرنّ عند كل تبديل بين العمل والاستراحة',
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            sound: const UriAndroidNotificationSound('content://settings/system/alarm_alert'),
            audioAttributesUsage: AudioAttributesUsage.alarm,
            // FLAG_INSISTENT: the tone repeats until the cue is taken down.
            additionalFlags: Int32List.fromList([4]),
            timeoutAfter: _cueRing.inMilliseconds,
          ),
          iOS: const DarwinNotificationDetails(presentSound: true, interruptionLevel: InterruptionLevel.active),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: c.title,
        body: c.body,
      );
    }
  }

  @override
  Future<void> cancelCues() async {
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.id >= _cueBase) await _plugin.cancel(id: p.id);
    }
    for (var i = 0; i < _maxCues; i++) {
      await _plugin.cancel(id: _cueBase + i);
    }
  }

  @override
  Future<void> snooze(AlarmPayload payload, {Duration delay = const Duration(minutes: 10)}) =>
      _schedule(snoozeId(payload.wirdId.hashCode & 0xFFFFFF), DateTime.now().add(delay), payload);

  @override
  Future<void> preview(AlarmPayload payload) =>
      _schedule(snoozeId(999999), DateTime.now().add(const Duration(seconds: 5)), payload);

  @override
  Future<void> dismissShown() async {
    final shown = await _android?.getActiveNotifications() ?? const <ActiveNotification>[];
    for (final n in shown) {
      if (n.id != null) await _plugin.cancel(id: n.id!);
    }
  }

  Future<void> _schedule(int id, DateTime at, AlarmPayload p) => _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: detailsFor(p.style),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: p.title,
        body: p.body,
        payload: p.encode(),
      );

  /// Call-style alarms ring on the alarm stream, repeat until answered
  /// (FLAG_INSISTENT) for up to a minute, and open full screen when locked.
  static NotificationDetails detailsFor(AlarmStyle style) => style == AlarmStyle.call
      ? NotificationDetails(
          android: AndroidNotificationDetails(
            'wird_call',
            'منبّه الأوراد',
            channelDescription: 'يرنّ بملء الشاشة مثل الاتصال',
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            additionalFlags: Int32List.fromList([4]),
            timeoutAfter: 60000,
            actions: const [
              AndroidNotificationAction(answerAction, 'أجب', showsUserInterface: true),
              AndroidNotificationAction(snoozeAction, 'لاحقاً'),
            ],
          ),
          iOS: const DarwinNotificationDetails(
            categoryIdentifier: _category,
            presentSound: true,
            interruptionLevel: InterruptionLevel.active,
          ),
        )
      : const NotificationDetails(
          android: AndroidNotificationDetails(
            'wird_reminder',
            'تذكير الأوراد',
            channelDescription: 'إشعار عادي بوقت الورد',
            importance: Importance.high,
            priority: Priority.high,
            actions: [AndroidNotificationAction(snoozeAction, 'لاحقاً')],
          ),
          iOS: DarwinNotificationDetails(categoryIdentifier: _category, presentSound: true),
        );
}

/// Handles "Later" pressed while the app is not running.
@pragma('vm:entry-point')
Future<void> onBackgroundAlarmResponse(NotificationResponse r) async {
  if (r.actionId != LocalNotificationsScheduler.snoozeAction) return;
  final p = AlarmPayload.decode(r.payload);
  if (p == null) return;
  tzdata.initializeTimeZones();
  try {
    await LocalNotificationsScheduler().snooze(p);
  } catch (e) {
    debugPrint('snooze failed: $e');
  }
}
