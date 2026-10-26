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

  String? get userName => _prefs.getString(_kName);
  Future<void> setUserName(String n) => _prefs.setString(_kName, n);
}
