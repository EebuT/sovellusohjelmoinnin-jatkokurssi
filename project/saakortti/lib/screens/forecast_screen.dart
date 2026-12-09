import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_format.dart';

// Second screen: 5-day forecast for the city given in the constructor
class ForecastScreen extends StatefulWidget {
  const ForecastScreen({
    super.key,
    required this.weather,
    required this.useFahrenheit,
  });

  final CurrentWeather weather;
  final bool useFahrenheit;

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  final _service = WeatherService();
  late Future<List<ForecastDay>> _forecast;

  static const _weekdays = ['ma', 'ti', 'ke', 'to', 'pe', 'la', 'su'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    // Coordinates instead of the name: a name from GPS may be ambiguous
    _forecast = _service.forecast(widget.weather.lat, widget.weather.lon);
  }

  // From week 7: open the city in the system browser
  Future<void> _openWikipedia() async {
    final uri = Uri.https(
      'fi.wikipedia.org',
      '/wiki/${Uri.encodeComponent(widget.weather.city)}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selainta ei voitu avata.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ennuste: ${widget.weather.city}'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: FutureBuilder<List<ForecastDay>>(
            future: _forecast,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LoadingView();
              }
              if (snapshot.hasError) {
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ErrorView(
                      message: snapshot.error.toString(),
                      onRetry: () => setState(_load),
                    ),
                  ],
                );
              }
              final days = snapshot.data ?? [];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (days.isEmpty)
                    const EmptyView(
                      icon: Icons.cloud_off,
                      text: 'Ennustetta ei ole saatavilla.',
                    ),
                  for (final day in days) _dayTile(day),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _openWikipedia,
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Lue kaupungista Wikipediasta'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _dayTile(ForecastDay day) {
    final f = widget.useFahrenheit;
    return Card(
      child: ListTile(
        leading: Icon(
          iconFor(day.conditionId),
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          '${_weekdays[day.date.weekday - 1]} ${day.date.day}.${day.date.month}.',
        ),
        subtitle: Text(capitalize(day.description)),
        trailing: Text(
          '${formatTemp(day.min, f)} / ${formatTemp(day.max, f)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
