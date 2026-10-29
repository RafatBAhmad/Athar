import 'dart:io';

import 'package:athar/data/alarms/alarm_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Release builds strip resources that only Dart refers to by name. A missing
  // notification icon makes the plugin throw at startup.
  test('the notification icon exists and is kept in release builds', () {
    const name = LocalNotificationsScheduler.notificationIcon;
    final keep = File('android/app/src/main/res/raw/keep.xml').readAsStringSync();
    expect(keep, contains('@drawable/$name'));
    expect(File('android/app/src/main/res/drawable-mdpi/$name.png').existsSync(), isTrue);
  });
}
