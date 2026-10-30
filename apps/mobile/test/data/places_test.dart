import 'package:athar/data/repositories/places.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ids are unique and the ones stored on phones still exist', () {
    expect(places.map((p) => p.id).toSet().length, places.length);
    for (final id in ['jerusalem', 'ramallah', 'nablus', 'salfit', 'hebron', 'gaza', 'amman', 'makkah', 'madinah',
        'riyadh', 'dubai', 'doha', 'kuwait', 'cairo', 'istanbul']) {
      expect(placeById(id).id, id);
    }
    expect(placeById('gone').id, 'jerusalem');
  });

  test('Palestine has its sixteen governorates; Biddya is in Salfit', () {
    final regions = placesByRegion('PS');
    expect(regions.length, 16);
    expect(regions['سلفيت']!.map((p) => p.name), containsAll(['بديا', 'سلفيت']));
    expect(placeById('ps-biddya').method, CalcMethod.muslimWorldLeague);
  });

  test('every place has a country and plausible coordinates', () {
    for (final p in places) {
      expect(countries.map((c) => c.code), contains(p.country));
      expect(p.latitude.abs(), lessThan(70));
      expect(p.longitude.abs(), lessThan(180));
    }
    // Palestinian places lie within Palestine's bounds.
    for (final p in places.where((p) => p.country == 'PS')) {
      expect(p.latitude, inInclusiveRange(31.2, 32.6), reason: p.name);
      expect(p.longitude, inInclusiveRange(34.2, 35.6), reason: p.name);
    }
  });

  test('the nearest place to a position', () {
    final (p, km) = nearestPlace(32.1140, 35.0560);
    expect(p.id, 'ps-biddya');
    expect(km, lessThan(1));
    expect(distanceKm(31.7683, 35.2137, 32.2211, 35.2544), closeTo(50, 2)); // Jerusalem–Nablus
  });
}
