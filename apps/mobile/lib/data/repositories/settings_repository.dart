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

  static const _kTheme = 'ui.theme';
  static const _kReadSize = 'read.size';
  static const _kReadSpacing = 'read.spacing';
  static const _kReadTashkeel = 'read.tashkeel';

  /// How adhkar are shown: theme, text size, line spacing and diacritics.
  ReadingSettings get reading => ReadingSettings(
        theme: ThemeChoice.values.asNameMap()[_prefs.getString(_kTheme)] ?? ThemeChoice.system,
        fontSize: _prefs.getDouble(_kReadSize) ?? ReadingSettings.defaultSize,
        spacing: LineSpacing.values.asNameMap()[_prefs.getString(_kReadSpacing)] ?? LineSpacing.medium,
        showTashkeel: _prefs.getBool(_kReadTashkeel) ?? true,
      );

  Future<void> setReading(ReadingSettings r) async {
    await _prefs.setString(_kTheme, r.theme.name);
    await _prefs.setDouble(_kReadSize, r.fontSize);
    await _prefs.setString(_kReadSpacing, r.spacing.name);
    await _prefs.setBool(_kReadTashkeel, r.showTashkeel);
  }

  static const _kFavorites = 'adhkar.favorites';

  /// Ids of the adhkar the user starred, most recent first.
  List<String> get favoriteAdhkar => _prefs.getStringList(_kFavorites) ?? const [];
  Future<void> setFavoriteAdhkar(List<String> ids) => _prefs.setStringList(_kFavorites, ids);

  static const _kCircleLinks = 'circles.links';

  /// Which book on this phone each reading circle follows, as `circleId:bookId`.
  List<String> get circleLinks => _prefs.getStringList(_kCircleLinks) ?? const [];
  Future<void> setCircleLinks(List<String> links) => _prefs.setStringList(_kCircleLinks, links);

  static const _kHijriOffset = 'hijri.offset';

  /// Days added to the calculated Hijri date, to follow the local moon sighting.
  int get hijriOffset => _prefs.getInt(_kHijriOffset) ?? 0;
  Future<void> setHijriOffset(int days) => _prefs.setInt(_kHijriOffset, days.clamp(-2, 2));

  static const _kPrayerAlarms = 'prayer.alarms';

  /// Alarms for the prayers themselves, as `prayer:style:minutesBefore`.
  List<String> get prayerAlarms => _prefs.getStringList(_kPrayerAlarms) ?? const [];
  Future<void> setPrayerAlarms(List<String> alarms) => _prefs.setStringList(_kPrayerAlarms, alarms);

  static const _kClockAlarms = 'clock.alarms';

  /// Alarms at times the user chose, each as JSON.
  List<String> get clockAlarms => _prefs.getStringList(_kClockAlarms) ?? const [];
  Future<void> setClockAlarms(List<String> alarms) => _prefs.setStringList(_kClockAlarms, alarms);

  static const _kAfterPrayer = 'prayer.afterReminder';

  /// Whether a reminder to read the adhkar comes after each prayer.
  bool get afterPrayerReminder => _prefs.getBool(_kAfterPrayer) ?? false;
  Future<void> setAfterPrayerReminder(bool on) => _prefs.setBool(_kAfterPrayer, on);

  static const _kLastBackup = 'backup.last';

  /// When the user last saved a backup, if ever.
  DateTime? get lastBackup {
    final ms = _prefs.getInt(_kLastBackup);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLastBackup(DateTime t) => _prefs.setInt(_kLastBackup, t.millisecondsSinceEpoch);

  /// The user's choices that a backup carries, by type. The device id stays
  /// with the device, so events keep saying where they were written.
  static const _backupDoubles = {_kLat, _kLon, _kReadSize};
  static const _backupInts = {_kMemoDir, _kMemoPerDay, _kHijriOffset};
  static const _backupStrings = {_kPlace, _kMethod, _kMadhab, _kName, _kTheme, _kReadSpacing};
  static const _backupBools = {_kGps, _kReadTashkeel, _kAfterPrayer};
  static const _backupStringLists = {_kFavorites, _kCircleLinks, _kPrayerAlarms, _kClockAlarms};

  Map<String, Object> exportForBackup() => {
        for (final k in {..._backupDoubles, ..._backupInts, ..._backupStrings, ..._backupBools, ..._backupStringLists})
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
        case List<Object?> v when _backupStringLists.contains(key):
          await _prefs.setStringList(key, v.whereType<String>().toList());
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

/// The app's colours: following the phone, or always light or dark.
enum ThemeChoice { system, light, dark }

/// Space between lines of adhkar, as a multiple of the text size.
enum LineSpacing {
  compact(1.7),
  medium(2.1),
  relaxed(2.6);

  const LineSpacing(this.height);
  final double height;
}

/// How adhkar are shown.
class ReadingSettings {
  const ReadingSettings({
    this.theme = ThemeChoice.system,
    this.fontSize = defaultSize,
    this.spacing = LineSpacing.medium,
    this.showTashkeel = true,
  });

  static const defaultSize = 22.0;
  static const minSize = 16.0;
  static const maxSize = 36.0;

  final ThemeChoice theme;
  final double fontSize;
  final LineSpacing spacing;

  /// When false, diacritics are hidden from adhkar, never from Quran text.
  final bool showTashkeel;

  ReadingSettings copyWith({ThemeChoice? theme, double? fontSize, LineSpacing? spacing, bool? showTashkeel}) =>
      ReadingSettings(
        theme: theme ?? this.theme,
        fontSize: (fontSize ?? this.fontSize).clamp(minSize, maxSize),
        spacing: spacing ?? this.spacing,
        showTashkeel: showTashkeel ?? this.showTashkeel,
      );
}
