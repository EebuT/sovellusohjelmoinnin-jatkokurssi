import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Second screen: gets the city through the constructor
class CityDetailsScreen extends StatelessWidget {
  const CityDetailsScreen({super.key, required this.city});

  final String city;

  Future<void> _openWikipedia(BuildContext context) async {
    final uri = Uri.https(
      'fi.wikipedia.org',
      '/wiki/${Uri.encodeComponent(city)}',
    );
    var opened = false;
    try {
      // Opens the system browser on Android, a new tab on web
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selainta ei voitu avata tällä laitteella.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tietoa: $city'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(city, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  'Lue lisää kaupungista Wikipediasta. Linkki avautuu '
                  'laitteen selaimeen.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openWikipedia(context),
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('Avaa Wikipedia'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Takaisin'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
