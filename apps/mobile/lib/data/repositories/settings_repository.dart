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
    await _prefs.setBool(_kGps, false);
  }

  static const _kGps = 'prayer.gps';

  /// Whether prayer times use the phone's own position rather than a listed place.
  bool get usesGps => _prefs.getBool(_kGps) ?? false;

  /// Uses the phone's position for prayer times. [nearest] names it and gives
  /// the country's usual calculation method.
  Future<void> setGpsLocation(double lat, double lon, Place nearest) async {
    await _prefs.setString(_kPlace, nearest.id);
    await _prefs.setDouble(_kLat, lat);
    await _prefs.setDouble(_kLon, lon);
    await _prefs.setString(_kMethod, nearest.method.name);
    await _prefs.setBool(_kGps, true);
  }

  Future<void> setMethod(CalcMethod m) => _prefs.setString(_kMethod, m.name);
  Future<void> setMadhab(AsrMadhab m) => _prefs.setString(_kMadhab, m.name);

  static const _kMemoDir = 'memo.direction';
  static const _kMemoPerDay = 'memo.perDay';

  /// Direction and pace of new memorization. The next page is derived from
  /// the event log, so it is not stored.
  MemorizationSettings get memorization => MemorizationSettings(
        direction: _prefs.getInt(_kMemoDir) ?? -1,
        pagesPerDay: _prefs.getInt(_kMemoPerDay) ?? 1,
      );

  Future<void> setMemorization(MemorizationSettings m) async {
    await _prefs.setInt(_kMemoDir, m.direction);
    await _prefs.setInt(_kMemoPerDay, m.pagesPerDay);
  }

  static const _kOnboarded = 'app.onboarded';

  /// Whether the welcome flow has been completed.
  bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded() => _prefs.setBool(_kOnboarded, true);

  String? get userName => _prefs.getString(_kName);
  Future<void> setUserName(String n) => _prefs.setString(_kName, n);

  static const _kLastBackup = 'backup.last';

  /// When the user last saved a backup, if ever.
  DateTime? get lastBackup {
    final ms = _prefs.getInt(_kLastBackup);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLastBackup(DateTime t) => _prefs.setInt(_kLastBackup, t.millisecondsSinceEpoch);

  /// The user's choices that a backup carries, by type. The device id stays
  /// with the device, so events keep saying where they were written.
  static const _backupDoubles = {_kLat, _kLon};
  static const _backupInts = {_kMemoDir, _kMemoPerDay};
  static const _backupStrings = {_kPlace, _kMethod, _kMadhab, _kName};
  static const _backupBools = {_kGps};

  Map<String, Object> exportForBackup() => {
        for (final k in {..._backupDoubles, ..._backupInts, ..._backupStrings, ..._backupBools})
          if (_prefs.get(k) case final Object v) k: v,
      };

  /// Applies settings from a backup. Unknown keys and wrong types are skipped.
  Future<void> importFromBackup(Map<String, Object?> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      switch (value) {
        case num v when _backupDoubles.contains(key):
          await _prefs.setDouble(key, v.toDouble());
        case int v when _backupInts.contains(key):
          await _prefs.setInt(key, v);
        case String v when _backupStrings.contains(key):
          await _prefs.setString(key, v);
        case bool v when _backupBools.contains(key):
          await _prefs.setBool(key, v);
        default:
          break;
      }
    }
  }
}

/// How the user memorizes new pages.
class MemorizationSettings {
  const MemorizationSettings({this.direction = -1, this.pagesPerDay = 1});

  /// -1 memorizes from An-Nas towards Al-Fatiha (the common way to start
  /// with Juz 'Amma); +1 from Al-Fatiha onwards.
  final int direction;
  final int pagesPerDay;

  MemorizationSettings copyWith({int? direction, int? pagesPerDay}) =>
      MemorizationSettings(
        direction: direction ?? this.direction,
        pagesPerDay: pagesPerDay ?? this.pagesPerDay,
      );
}
