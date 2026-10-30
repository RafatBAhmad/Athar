import 'dart:math' as math;

import '../../domain/prayer/prayer_times.dart';

part 'places_data.g.dart';

/// A country the user can pick, with its usual prayer-time convention.
class Country {
  const Country(this.code, this.name, this.method);
  final String code;
  final String name;

  /// The convention most used there; the user can override it.
  final CalcMethod method;
}

/// A city, town or village. In Palestine each belongs to a governorate.
class Place {
  const Place(this.id, this.name, this.latitude, this.longitude, this.country, {this.region = ''});
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;

  /// The governorate, for Palestinian places; empty elsewhere.
  final String region;

  CalcMethod get method => countryByCode(country).method;
}

final Place defaultPlace = places.firstWhere((p) => p.id == 'jerusalem');

/// The place with [id], or [defaultPlace] for an id no longer listed.
Place placeById(String id) => places.firstWhere((p) => p.id == id, orElse: () => defaultPlace);

Country countryByCode(String code) => countries.firstWhere((c) => c.code == code, orElse: () => countries.first);

/// Places in [country], grouped by region in the order they are listed.
Map<String, List<Place>> placesByRegion(String country) {
  final out = <String, List<Place>>{};
  for (final p in places) {
    if (p.country == country) out.putIfAbsent(p.region, () => []).add(p);
  }
  return out;
}

/// Great-circle distance in kilometres.
double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// The listed place closest to a position, and how far it is.
(Place, double) nearestPlace(double lat, double lon) {
  var best = places.first;
  var bestKm = double.infinity;
  for (final p in places) {
    final d = distanceKm(lat, lon, p.latitude, p.longitude);
    if (d < bestKm) {
      best = p;
      bestKm = d;
    }
  }
  return (best, bestKm);
}
