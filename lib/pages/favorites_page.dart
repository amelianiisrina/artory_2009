import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/artwork_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/artwork_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengakses ArtworkProvider sekaligus mendengarkan
    // perubahan state agar halaman diperbarui otomatis.
    final provider = context.watch<ArtworkProvider>();

    // Mengambil daftar artwork yang sudah disimpan sebagai favorit.
    final favorites = provider.favorites;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'My Favorites',
          style: AppTextStyles.sectionHeading.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),

      // Menampilkan empty state jika belum ada artwork favorit.
      // Jika tersedia, tampilkan dalam bentuk grid.
      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: AppColors.softViolet,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: AppTextStyles.sectionHeading.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Save artworks you love to find them here.',
                    style: AppTextStyles.caption.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              // Menampilkan artwork menggunakan grid dua kolom.
              // Builder membuat item secara bertahap sesuai kebutuhan.
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: 0.65,
              ),
              itemBuilder: (context, index) {
                // Mengambil artwork berdasarkan index dalam daftar favorit.
                final artwork = favorites[index];

                // Dismissible memungkinkan item dihapus dengan swipe.
                return Dismissible(
                  // Key unik untuk mengidentifikasi setiap item.
                  key: ValueKey(artwork.id),

                  // Swipe hanya diperbolehkan dari kanan ke kiri.
                  direction: DismissDirection.endToStart,

                  // Tampilan latar ketika item digeser.
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.berry,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),

                  // Menghapus artwork dari daftar favorit melalui Provider.
                  onDismissed: (_) {
                    provider.toggleFavorite(artwork);
                  },

                  // Menggunakan kembali widget ArtworkCard
                  // untuk menampilkan informasi artwork.
                  child: ArtworkCard(
                    artwork: artwork,
                    isFavorite: true,
                  ),
                );
              },
            ),
    );
  }
}