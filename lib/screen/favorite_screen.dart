import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi_nada/data/candi_data.dart';
import 'package:wisata_candi_nada/models/candi.dart';
import 'package:wisata_candi_nada/screen/detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Candi> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Mengambil daftar candi favorit dari SharedPreferences
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    final favorites = signedIn
        ? candiList
            .where((c) => prefs.getBool('favorite_${c.name}') ?? false)
            .toList()
        : <Candi>[];

    if (!mounted) return;
    setState(() {
      _favorites = favorites;
    });
  }

  Future<void> _removeFavorite(Candi candi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('favorite_${candi.name}', false);
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Candi Favorit'),
      ),
      body: _favorites.isEmpty
          ? const Center(
              child: Text('Belum ada candi favorit'),
            )
          : ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final candi = _favorites[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        candi.imageAsset,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(candi.name),
                    subtitle: Text(candi.location),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => _removeFavorite(candi),
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(candi: candi),
                        ),
                      );
                      // Muat ulang setelah kembali dari DetailScreen
                      _loadFavorites();
                    },
                  ),
                );
              },
            ),
    );
  }
}