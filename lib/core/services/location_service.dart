import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.placeName,
  });

  final double latitude;
  final double longitude;
  final String placeName;
}

class LocationService {
  Future<LocationSnapshot> getCurrentSnapshot() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw Exception('Location service is disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission is denied.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final first = placemarks.isNotEmpty ? placemarks.first : null;
    final label = [
      first?.subLocality,
      first?.locality,
      first?.administrativeArea,
    ].whereType<String>().where((e) => e.trim().isNotEmpty).join(', ');

    return LocationSnapshot(
      latitude: position.latitude,
      longitude: position.longitude,
      placeName: label.isEmpty ? 'Unknown area' : label,
    );
  }
}
