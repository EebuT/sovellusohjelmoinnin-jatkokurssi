import 'package:flutter/material.dart';

// Gets everything it shows through the constructor, so it needs no state
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.city,
    required this.celsius,
    required this.useFahrenheit,
  });

  final String city;
  final double celsius;
  final bool useFahrenheit;

  String get _temperatureText {
    if (useFahrenheit) {
      final f = celsius * 9 / 5 + 32;
      return '${f.toStringAsFixed(1)} °F';
    }
    return '${celsius.toStringAsFixed(1)} °C';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              celsius < 0 ? Icons.ac_unit : Icons.wb_cloudy,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(city, style: textTheme.headlineMedium),
            Text(_temperatureText, style: textTheme.displaySmall),
            Text(
              celsius < 0 ? 'Pakkasta' : 'Plussan puolella',
              style: textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
