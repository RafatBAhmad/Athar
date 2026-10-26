import '../../domain/prayer/prayer_times.dart';

/// A city the user can pick before location access is added.
class Place {
  const Place(this.id, this.name, this.latitude, this.longitude, this.method);
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  /// The convention most used locally; the user can override it.
  final CalcMethod method;
}

const places = <Place>[
  Place('jerusalem', 'القدس', 31.7683, 35.2137, CalcMethod.muslimWorldLeague),
  Place('ramallah', 'رام الله', 31.9038, 35.2034, CalcMethod.muslimWorldLeague),
  Place('nablus', 'نابلس', 32.2211, 35.2544, CalcMethod.muslimWorldLeague),
  Place('salfit', 'سلفيت', 32.0853, 35.1808, CalcMethod.muslimWorldLeague),
  Place('hebron', 'الخليل', 31.5326, 35.0998, CalcMethod.muslimWorldLeague),
  Place('gaza', 'غزة', 31.5017, 34.4668, CalcMethod.muslimWorldLeague),
  Place('amman', 'عمّان', 31.9539, 35.9106, CalcMethod.jordan),
  Place('makkah', 'مكة المكرمة', 21.4225, 39.8262, CalcMethod.ummAlQura),
  Place('madinah', 'المدينة المنورة', 24.4672, 39.6111, CalcMethod.ummAlQura),
  Place('riyadh', 'الرياض', 24.7136, 46.6753, CalcMethod.ummAlQura),
  Place('dubai', 'دبي', 25.2048, 55.2708, CalcMethod.dubai),
  Place('doha', 'الدوحة', 25.2854, 51.5310, CalcMethod.qatar),
  Place('kuwait', 'الكويت', 29.3759, 47.9774, CalcMethod.kuwait),
  Place('cairo', 'القاهرة', 30.0444, 31.2357, CalcMethod.egyptian),
  Place('istanbul', 'إسطنبول', 41.0082, 28.9784, CalcMethod.turkiye),
];

final defaultPlace = places.first;

Place placeById(String id) =>
    places.firstWhere((p) => p.id == id, orElse: () => defaultPlace);
