import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../domain/prayer/prayer_times.dart';
import 'places.dart';

/// Small key-value settings: location, calculation method, device id.
class SettingsRepository {
  SettingsRepository(this._prefs);
  final SharedPreferences _prefs;

  static const _kLat = 'prayer.lat';
  static const _kLon = 'prayer.lon';
  static const _kPlace = 'prayer.place';
  static const _kMethod = 'prayer.method';
  static const _kMadhab = 'prayer.madhab';
  static const _kDevice = 'device.id';
  static const _kName = 'user.name';

  /// Stable per install; tags events for sync.
  String get deviceId {
    final existing = _prefs.getString(_kDevice);
    if (existing != null) return existing;
    final id = const Uuid().v4();
    _prefs.setString(_kDevice, id);
    return id;
  }

  String get placeId => _prefs.getString(_kPlace) ?? defaultPlace.id;

  PrayerSettings get prayerSettings {
    final place = placeById(placeId);
    return PrayerSettings(
      latitude: _prefs.getDouble(_kLat) ?? place.latitude,
      longitude: _prefs.getDouble(_kLon) ?? place.longitude,
      method: CalcMethod.values.asNameMap()[_prefs.getString(_kMethod)] ?? place.method,
      madhab: AsrMadhab.values.asNameMap()[_prefs.getString(_kMadhab)] ?? AsrMadhab.shafi,
    );
  }

  Future<void> setPlace(Place p) async {
    await _prefs.setString(_kPlace, p.id);
    await _prefs.setDouble(_kLat, p.latitude);
    await _prefs.setDouble(_kLon, p.longitude);
    await _prefs.setString(_kMethod, p.method.name);
  }

  Future<void> setMethod(CalcMethod m) => _prefs.setString(_kMethod, m.name);
  Future<void> setMadhab(AsrMadhab m) => _prefs.setString(_kMadhab, m.name);

  static const _kMemoNext = 'memo.next';
  static const _kMemoDir = 'memo.direction';
  static const _kMemoPerDay = 'memo.perDay';

  /// Where new memorization continues. Null until the user starts.
  MemorizationSettings get memorization => MemorizationSettings(
        nextPage: _prefs.getInt(_kMemoNext),
        direction: _prefs.getInt(_kMemoDir) ?? -1,
        pagesPerDay: _prefs.getInt(_kMemoPerDay) ?? 1,
      );

  Future<void> setMemorization(MemorizationSettings m) async {
    if (m.nextPage == null) {
      await _prefs.remove(_kMemoNext);
    } else {
      await _prefs.setInt(_kMemoNext, m.nextPage!);
    }
    await _prefs.setInt(_kMemoDir, m.direction);
    await _prefs.setInt(_kMemoPerDay, m.pagesPerDay);
  }

  static const _kOnboarded = 'app.onboarded';

  /// Whether the welcome flow has been completed.
  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded() => _prefs.setBool(_kOnboarded, true);

  String? get userName => _prefs.getString(_kName);
  Future<void> setUserName(String n) => _prefs.setString(_kName, n);
}

/// How the user memorizes new pages.
class MemorizationSettings {
  const MemorizationSettings({this.nextPage, this.direction = -1, this.pagesPerDay = 1});

  /// The next page to memorize, or null when no plan is set.
  final int? nextPage;

  /// -1 memorizes from An-Nas towards Al-Fatiha (the common way to start
  /// with Juz 'Amma); +1 from Al-Fatiha onwards.
  final int direction;
  final int pagesPerDay;

  MemorizationSettings copyWith({int? nextPage, int? direction, int? pagesPerDay}) =>
      MemorizationSettings(
        nextPage: nextPage ?? this.nextPage,
        direction: direction ?? this.direction,
        pagesPerDay: pagesPerDay ?? this.pagesPerDay,
      );
}
