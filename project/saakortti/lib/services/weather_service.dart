import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

// Error with a message that can be shown to the user as is
class WeatherException implements Exception {
  const WeatherException(this.message);
  final String message;

  @override
  String toString() => message;
}

// All OpenWeather calls go through this class
class WeatherService {
  // Comes from env.json: flutter run --dart-define-from-file=env.json
  static const _apiKey = String.fromEnvironment('OPEN_WEATHER_API_KEY');
  static const _host = 'api.openweathermap.org';

  Future<CurrentWeather> currentByCity(String city) async {
    final json = await _get('/data/2.5/weather', {'q': city});
    return CurrentWeather.fromJson(json);
  }

  Future<CurrentWeather> currentByLocation(double lat, double lon) async {
    final json = await _get('/data/2.5/weather', {
      'lat': '$lat',
      'lon': '$lon',
    });
    return CurrentWeather.fromJson(json);
  }

  Future<List<ForecastDay>> forecast(double lat, double lon) async {
    final json = await _get('/data/2.5/forecast', {
      'lat': '$lat',
      'lon': '$lon',
    });
    return ForecastDay.listFromJson(json);
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> params,
  ) async {
    if (_apiKey.isEmpty) {
      throw const WeatherException(
        'API-avain puuttuu. Käynnistä sovellus komennolla '
        'flutter run --dart-define-from-file=env.json',
      );
    }
    final uri = Uri.https(_host, path, {
      ...params,
      'units': 'metric',
      'lang': 'fi',
      'appid': _apiKey,
    });

    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const WeatherException('Palvelin ei vastannut ajoissa.');
    } catch (_) {
      // SocketException on Android, ClientException on web
      throw const WeatherException(
        'Ei verkkoyhteyttä. Tarkista yhteys ja yritä uudelleen.',
      );
    }

    switch (response.statusCode) {
      case 200:
        return jsonDecode(response.body) as Map<String, dynamic>;
      case 401:
        throw const WeatherException('API-avain on virheellinen.');
      case 404:
        throw const WeatherException('Kaupunkia ei löytynyt.');
      default:
        throw WeatherException(
          'Säätietoja ei saatu (virhe ${response.statusCode}).',
        );
    }
  }
}
