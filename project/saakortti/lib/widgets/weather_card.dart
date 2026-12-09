import 'package:flutter/material.dart';

import '../models/weather.dart';
import 'weather_format.dart';

// Shows one CurrentWeather. Stateless: everything comes in through the
// constructor and the star tap goes back to the parent.
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    required this.useFahrenheit,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final CurrentWeather weather;
  final bool useFahrenheit;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 8, 24),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    weather.country.isEmpty
                        ? weather.city
                        : '${weather.city}, ${weather.country}',
                    style: textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: isFavorite
                      ? 'Poista suosikeista'
                      : 'Lisää suosikkeihin',
                  onPressed: onFavoriteTap,
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_border,
                    color: isFavorite ? Colors.amber : null,
                  ),
                ),
              ],
            ),
            Icon(iconFor(weather.conditionId), size: 72, color: colors.primary),
            Text(
              formatTemp(weather.temp, useFahrenheit),
              style: textTheme.displayMedium,
            ),
            Text(capitalize(weather.description), style: textTheme.titleMedium),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Detail(
                    'Tuntuu kuin',
                    formatTemp(weather.feelsLike, useFahrenheit),
                  ),
                  _Detail('Kosteus', '${weather.humidity} %'),
                  _Detail('Tuuli', '${weather.windSpeed.round()} m/s'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
