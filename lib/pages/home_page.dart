import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/artwork_provider.dart';

import 'explore_page.dart';
import 'favorites_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Menyimpan index halaman yang sedang dipilih.
  // 0 = Explore, 1 = Favorites, 2 = Profile.
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    // Mengambil ArtworkProvider yang sudah disediakan
    // oleh AuthGate tanpa berlangganan perubahan state.
    final artworkProvider = context.read<ArtworkProvider>();

    // Menjadwalkan pemanggilan fungsi setelah callback
    // initState selesai dijalankan.
    Future.microtask(() {
      // Mengambil data artwork dan data favorit pengguna
      // ketika HomePage pertama kali dibuat.
      artworkProvider.loadArtworks();
      artworkProvider.loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar hanya ditampilkan ketika halaman Explore dipilih.
      appBar: _selectedIndex == 0
          ? AppBar(
              title: Row(
                children: [
                  ClipRRect(
                    // Membuat sudut gambar logo menjadi melengkung.
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Artory'),
                ],
              ),
            )
          : null,

      // Menampilkan halaman berdasarkan index yang dipilih.
      body: _selectedIndex == 0
          ? const ExplorePage()
          : _selectedIndex == 1
              ? const FavoritesPage()
              : const ProfilePage(),

      // Navigasi utama untuk berpindah antarhalaman.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,

        // Memperbarui index ketika pengguna memilih navigasi.
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}