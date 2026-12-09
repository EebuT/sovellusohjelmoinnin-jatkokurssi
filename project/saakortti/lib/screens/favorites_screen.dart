import 'package:flutter/material.dart';

import '../services/favorites_store.dart';
import '../widgets/state_views.dart';

// Third screen: saved cities. Tapping one returns it to the home screen
// with Navigator.pop(context, city).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _store = FavoritesStore();
  List<String>? _favorites;

  @override
  void initState() {
    super.initState();
    _store.loadFavorites().then((value) {
      if (mounted) setState(() => _favorites = value);
    });
  }

  Future<void> _remove(String city) async {
    setState(() => _favorites = _favorites!.toList()..remove(city));
    await _store.saveFavorites(_favorites!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$city poistettiin suosikeista')));
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favorites;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suosikit'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: favorites == null
              ? const LoadingView()
              : favorites.isEmpty
              ? const EmptyView(
                  icon: Icons.star_border,
                  text:
                      'Ei suosikkeja vielä. Lisää kaupunki tähdellä '
                      'sääkortista.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final city in favorites)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.location_city),
                          title: Text(city),
                          onTap: () => Navigator.pop(context, city),
                          trailing: IconButton(
                            tooltip: 'Poista',
                            onPressed: () => _remove(city),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
