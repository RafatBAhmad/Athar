import 'package:geolocator/geolocator.dart';

/// Why the phone's position could not be read.
enum LocationFailure { serviceOff, denied, deniedForever, unavailable }

/// Reads the phone's position once, for prayer times. Tests replace it.
abstract class LocationService {
  /// Asks for permission if needed. Throws [LocationFailure] on failure.
  Future<({double lat, double lon})> current();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<({double lat, double lon})> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw LocationFailure.serviceOff;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) throw LocationFailure.deniedForever;
    if (permission == LocationPermission.denied) throw LocationFailure.denied;
    try {
      // A town-level fix is plenty for prayer times and is quick and cheap.
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return (lat: p.latitude, lon: p.longitude);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) throw LocationFailure.unavailable;
      return (lat: last.latitude, lon: last.longitude);
    }
  }
}
