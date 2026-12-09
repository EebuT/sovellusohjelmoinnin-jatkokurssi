import 'package:flutter/material.dart';

import 'screens/city_details_screen.dart';
import 'widgets/weather_card.dart';

void main() {
  runApp(const FlutterExplorerApp());
}

class FlutterExplorerApp extends StatelessWidget {
  const FlutterExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sääkortti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const WeatherScreen(),
    );
  }
}

// Owns the user input and the changing state
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _controller = TextEditingController();
  String _city = 'Tampere';
  // AI-assisted change: Celsius / Fahrenheit switch
  bool _useFahrenheit = false;

  // Local test data: no REST in this exercise
  static const _temperatures = {
    'tampere': 4.5,
    'helsinki': 6.0,
    'oulu': -3.0,
    'rovaniemi': -8.5,
  };

  double get _celsius => _temperatures[_city.toLowerCase()] ?? 0.0;

  void _search() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kirjoita kaupungin nimi')));
      return;
    }
    // Close the keyboard after a search
    FocusScope.of(context).unfocus();
    // user action -> setState -> state changes -> build() runs again
    setState(() {
      _city = text;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sääkortti'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Center(
        // Optional extra: limit the width in a wide browser window
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Kaupunki',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.search),
                label: const Text('Hae'),
              ),
              SwitchListTile(
                title: const Text('Näytä Fahrenheit-asteina'),
                value: _useFahrenheit,
                onChanged: (value) => setState(() => _useFahrenheit = value),
              ),
              const SizedBox(height: 12),
              WeatherCard(
                city: _city,
                celsius: _celsius,
                useFahrenheit: _useFahrenheit,
              ),
              const SizedBox(height: 12),
              // Week 7: Home -> Navigator.push -> details -> Navigator.pop
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CityDetailsScreen(city: _city),
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('Kaupungin tiedot'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
