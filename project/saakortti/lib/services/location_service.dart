import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}

// Asks for the location permission when needed and returns the position
class LocationService {
  Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('Sijaintipalvelu on pois päältä.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        'Sijaintilupa evättiin. Voit hakea kaupungin nimellä.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Sijaintilupa on estetty. Salli se laitteen asetuksista.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(locationSettings: _settings);
    } catch (_) {
      throw const LocationException('Sijaintia ei saatu. Yritä uudelleen.');
    }
  }

  // On Android use the platform LocationManager with GPS: the default Google
  // Play services provider showed an extra "location accuracy" consent
  // dialog on the emulator, and low accuracy found no network provider.
  // Elsewhere (web) low accuracy is enough for weather.
  LocationSettings get _settings {
    const timeLimit = Duration(seconds: 15);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        forceLocationManager: true,
        timeLimit: timeLimit,
      );
    }
    return const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: timeLimit,
    );
  }
}
