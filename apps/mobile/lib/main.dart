import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/router.dart';
import 'data/alarms/alarm_service.dart';
import 'features/alarms/alarm_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Reminders tapped while the app runs navigate through the router;
  // a reminder that launched the app decides where it opens.
  late final ProviderContainer container;
  final scheduler = LocalNotificationsScheduler();
  (AlarmPayload, AlarmAction)? launch;
  try {
    launch = await scheduler.init((payload, action) {
      if (action == AlarmAction.snoozed) return;
      container.read(routerProvider).go(routeForAlarm(payload, action));
    });
  } catch (e, s) {
    // Reminders failing must never keep the app from opening.
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s, library: 'alarms'));
  }

  container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    alarmSchedulerProvider.overrideWithValue(scheduler),
    if (launch != null) initialLocationProvider.overrideWithValue(routeForAlarm(launch.$1, launch.$2)),
  ]);
  runApp(UncontrolledProviderScope(container: container, child: const AtharApp()));
}
