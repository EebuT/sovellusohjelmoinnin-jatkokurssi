import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/favorites_store.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_card.dart';
import 'favorites_screen.dart';
import 'forecast_screen.dart';

// Main screen: search by city or location, show the current weather
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  final _weatherService = WeatherService();
  final _locationService = LocationService();
  final _store = FavoritesStore();

  // UI state: exactly one of loading / error / weather is shown
  bool _loading = false;
  String? _error;
  CurrentWeather? _weather;
  List<String> _favorites = [];
  bool _useFahrenheit = false;

  // What "Yritä uudelleen" repeats
  Future<void> Function()? _lastRequest;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  // Load favourites and show the last searched city, Tampere by default
  Future<void> _restore() async {
    final favorites = await _store.loadFavorites();
    final lastCity = await _store.loadLastCity();
    if (!mounted) return;
    setState(() => _favorites = favorites);
    await _searchCity(lastCity ?? 'Tampere');
  }

  // Runs a request and moves the screen through loading -> data / error
  Future<void> _run(Future<CurrentWeather> Function() request) async {
    _lastRequest = () => _run(request);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final weather = await request();
      await _store.saveLastCity(weather.city);
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _searchCity(String city) =>
      _run(() => _weatherService.currentByCity(city));

  void _onSearch() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kirjoita kaupungin nimi')));
      return;
    }
    FocusScope.of(context).unfocus();
    _searchCity(text);
  }

  void _onUseLocation() {
    FocusScope.of(context).unfocus();
    _run(() async {
      final position = await _locationService.currentPosition();
      return _weatherService.currentByLocation(
        position.latitude,
        position.longitude,
      );
    });
  }

  Future<void> _toggleFavorite(String city) async {
    setState(() {
      _favorites = _favorites.contains(city)
          ? (_favorites.toList()..remove(city))
          : [..._favorites, city];
    });
    await _store.saveFavorites(_favorites);
  }

  Future<void> _openFavorites() async {
    // The favourites screen returns the tapped city, or null on back
    final city = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
    // Favourites may have been removed there
    final favorites = await _store.loadFavorites();
    if (!mounted) return;
    setState(() => _favorites = favorites);
    if (city != null) {
      // Navigator gives focus back to the text field; close the keyboard
      FocusManager.instance.primaryFocus?.unfocus();
      _controller.text = city;
      await _searchCity(city);
    }
  }

  void _openForecast(CurrentWeather weather) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ForecastScreen(weather: weather, useFahrenheit: _useFahrenheit),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sääkortti'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            tooltip: 'Suosikit',
            onPressed: _openFavorites,
            icon: const Icon(Icons.star),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  labelText: 'Kaupunki',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _onSearch(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _loading ? null : _onSearch,
                      icon: const Icon(Icons.search),
                      label: const Text('Hae'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _onUseLocation,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Oma sijainti'),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Näytä Fahrenheit-asteina'),
                value: _useFahrenheit,
                onChanged: (value) => setState(() => _useFahrenheit = value),
              ),
              if (_loading)
                const LoadingView()
              else if (_error != null)
                ErrorView(message: _error!, onRetry: () => _lastRequest?.call())
              else if (weather != null) ...[
                WeatherCard(
                  weather: weather,
                  useFahrenheit: _useFahrenheit,
                  isFavorite: _favorites.contains(weather.city),
                  onFavoriteTap: () => _toggleFavorite(weather.city),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _openForecast(weather),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('5 päivän ennuste'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
