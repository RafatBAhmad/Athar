import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/location/location_service.dart';
import '../../data/repositories/places.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/shared/arabic.dart';
import '../../l10n/gen/app_localizations.dart';

final locationServiceProvider = Provider<LocationService>((ref) => GeolocatorLocationService());

/// Where prayer times are computed: a listed place, or the phone's own
/// position named after the nearest listed place.
class LocationChoice {
  const LocationChoice(this.place, {this.lat, this.lon});
  final Place place;
  final double? lat;
  final double? lon;
  bool get gps => lat != null;
}

/// "بديا · سلفيت" for a listed place; "موقعي الحالي · قرب بديا" for GPS.
String locationLabel(AppLocalizations l, Place place, {required bool gps}) {
  final name = place.region.isEmpty || place.region == place.name
      ? '${place.name} · ${countryByCode(place.country).name}'
      : '${place.name} · ${place.region}';
  return gps ? l.gpsNear(place.name) : name;
}

String currentLocationLabel(AppLocalizations l, SettingsRepository repo) =>
    locationLabel(l, placeById(repo.placeId), gps: repo.usesGps);

/// Saves [choice] as the place prayer times are computed for.
Future<void> applyLocation(WidgetRef ref, LocationChoice choice) {
  final notifier = ref.read(prayerSettingsProvider.notifier);
  return choice.gps
      ? notifier.setGpsLocation(choice.lat!, choice.lon!, choice.place)
      : notifier.setPlace(choice.place);
}

/// Country, then governorate (in Palestine), then city or village; or the
/// phone's position. Returns null when the user backs out.
Future<LocationChoice?> pickLocation(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlacePickerScreen()));

class PlacePickerScreen extends ConsumerStatefulWidget {
  const PlacePickerScreen({super.key});

  @override
  ConsumerState<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends ConsumerState<PlacePickerScreen> {
  final _search = TextEditingController();
  Country? _country;
  String? _region;
  bool _locating = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    final l = AppLocalizations.of(context);
    setState(() => _locating = true);
    try {
      final pos = await ref.read(locationServiceProvider).current();
      final (nearest, _) = nearestPlace(pos.lat, pos.lon);
      if (mounted) Navigator.pop(context, LocationChoice(nearest, lat: pos.lat, lon: pos.lon));
    } on LocationFailure catch (f) {
      if (!mounted) return;
      setState(() => _locating = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(switch (f) {
          LocationFailure.serviceOff => l.gpsOff,
          LocationFailure.denied => l.gpsDenied,
          LocationFailure.deniedForever => l.gpsDeniedForever,
          LocationFailure.unavailable => l.gpsUnavailable,
        }),
      ));
    }
  }

  /// One level up, or out of the picker.
  void _back() => setState(() {
        if (_region != null) {
          _region = null;
        } else {
          _country = null;
        }
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = foldArabic(_search.text.trim());
    final atTop = _country == null && q.isEmpty;

    final List<Widget> items;
    if (q.isNotEmpty) {
      items = [
        for (final p in places)
          if (foldArabic(p.name).contains(q) || foldArabic(p.region).contains(q))
            _placeTile(p, subtitle: p.region.isEmpty ? countryByCode(p.country).name : '${p.region} · ${countryByCode(p.country).name}'),
      ];
      if (items.isEmpty) {
        items.add(Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l.placeNotListed, textAlign: TextAlign.center, style: AppText.muted(13)),
        ));
      }
    } else if (_country == null) {
      items = [
        for (final c in countries)
          ListTile(
            title: Text(c.name, style: AppText.body(15.5)),
            trailing: const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
            onTap: () => setState(() => _country = c),
          ),
      ];
    } else {
      final regions = placesByRegion(_country!.code);
      if (_region == null && regions.length > 1) {
        items = [
          for (final MapEntry(key: region, value: list) in regions.entries)
            ListTile(
              title: Text(l.governorate(region), style: AppText.body(15.5)),
              subtitle: Text(l.placesCount(list.length), style: AppText.muted(12)),
              trailing: const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
              onTap: () => setState(() => _region = region),
            ),
        ];
      } else {
        final list = [...regions[_region ?? regions.keys.first]!]..sort((a, b) => a.name.compareTo(b.name));
        items = [for (final p in list) _placeTile(p)];
      }
    }

    return PopScope(
      canPop: atTop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_region != null ? l.governorate(_region!) : _country?.name ?? l.chooseLocation),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Material(
              color: AppColors.dawn.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _locating ? null : _useGps,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    _locating
                        ? const SizedBox(
                            width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.dawn))
                        : const Icon(Icons.my_location_rounded, color: AppColors.dawn),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.useMyLocation, style: AppText.body(15, w: FontWeight.w500)),
                        Text(l.useMyLocationHint, style: AppText.muted(12)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.searchPlace,
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
                filled: true,
                fillColor: AppColors.panel2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
          // Keyed per level, so each list starts at its top.
          Expanded(child: ListView(key: ValueKey('${_country?.code}/$_region/$q'), children: items)),
        ]),
      ),
    );
  }

  Widget _placeTile(Place p, {String? subtitle}) => ListTile(
        title: Text(p.name, style: AppText.body(15.5)),
        subtitle: subtitle == null ? null : Text(subtitle, style: AppText.muted(12)),
        onTap: () => Navigator.pop(context, LocationChoice(p)),
      );
}
