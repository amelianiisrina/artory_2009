import 'package:flutter_html/flutter_html.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/artwork_provider.dart';

class ArtworkDetailPage extends StatefulWidget {
  // Menyimpan data artwork yang dikirim dari halaman sebelumnya.
  final Artwork artwork;

  const ArtworkDetailPage({
    super.key,
    required this.artwork,
  });

  @override
  State<ArtworkDetailPage> createState() => _ArtworkDetailPageState();
}

class _ArtworkDetailPageState extends State<ArtworkDetailPage> {
  // Controller untuk memantau posisi scroll halaman detail.
  final ScrollController _scrollController = ScrollController();

  // Mengatur apakah judul artwork ditampilkan pada AppBar.
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();

    // Memasang listener untuk memantau perubahan posisi scroll.
    _scrollController.addListener(_handleScroll);
  }

  // Mengatur kemunculan judul berdasarkan posisi scroll.
  void _handleScroll() {
    // Judul akan muncul ketika scroll melewati 320 pixel.
    const threshold = 320.0;

    final shouldShowTitle = _scrollController.offset > threshold;

    // Memperbarui state hanya jika kondisi tampilnya judul berubah.
    if (shouldShowTitle != _showTitle) {
      setState(() {
        _showTitle = shouldShowTitle;
      });
    }
  }

  @override
  void dispose() {
    // Melepaskan listener dan controller ketika halaman ditutup.
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil data artwork yang diterima melalui constructor.
    final artwork = widget.artwork;

    // Mendengarkan perubahan ArtworkProvider untuk memperbarui ikon favorit.
    final provider = context.watch<ArtworkProvider>();
    final isFavorite = provider.isFavorite(artwork.id);

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // SliverAppBar dapat berubah ukuran mengikuti posisi scroll.
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            foregroundColor: theme.colorScheme.onSurface,

            // Judul muncul secara bertahap setelah melewati threshold.
            title: AnimatedOpacity(
              opacity: _showTitle ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: Text(
                artwork.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            centerTitle: true,
            actions: [
              // Tombol untuk menambah atau menghapus artwork dari favorit.
              IconButton(
                onPressed: () {
                  // Menggunakan read untuk memanggil fungsi Provider
                  // tanpa membuat callback ini berlangganan perubahan state.
                  context
                      .read<ArtworkProvider>()
                      .toggleFavorite(artwork);
                },

                // Ikon mengikuti status favorit artwork saat ini.
                icon: Icon(
                  isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: isFavorite
                      ? AppColors.berry
                      : theme.colorScheme.onSurface,
                ),
              ),
            ],

            // Bagian fleksibel AppBar yang menampilkan gambar artwork.
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Hero membuat transisi gambar antarhalaman menjadi animasi.
                  // Tag harus sama dengan Hero pada ArtworkCard.
                  Hero(
                    tag: 'artwork-${artwork.id}',
                    child: artwork.imageUrl.isNotEmpty
                        ? Image.network(
                            artwork.imageUrl,
                            headers: {
                              'AIC-User-Agent':
                                  'Artory (contact: amelianiisrina@gmail.com)',
                            },
                            fit: BoxFit.cover,

                            // Menampilkan placeholder selama gambar dimuat.
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }

                              return Container(
                                color: AppColors.lavender,
                                child: const Center(
                                  child: Icon(
                                    Icons.image_outlined,
                                    size: 36,
                                    color: AppColors.deepPlum,
                                  ),
                                ),
                              );
                            },

                            // Menampilkan fallback jika gambar gagal dimuat.
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.lavender,
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          )
                        : Container(
                            // Fallback jika URL gambar kosong.
                            color: AppColors.lavender,
                            child: const Icon(
                              Icons.image_not_supported,
                            ),
                          ),
                  ),

                  // Gradient transition at the bottom of artwork
                  // Memberikan transisi visual antara gambar dan konten.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                              theme.scaffoldBackgroundColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // SliverToBoxAdapter digunakan untuk memasukkan
          // konten widget biasa ke dalam CustomScrollView.
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Menampilkan judul dan nama seniman.
                  Text(
                    artwork.title,
                    style: AppTextStyles.artworkTitle.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    artwork.artist,
                    style: AppTextStyles.body.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 20),

                  // Bagian informasi tambahan artwork.
                  Text(
                    'Artwork Details',
                    style: AppTextStyles.sectionHeading.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Menggunakan helper untuk menampilkan informasi.
                  // Data kosong atau tidak diketahui akan disembunyikan.
                  _buildInfo('Date', artwork.date),
                  _buildInfo('Medium', artwork.medium),
                  _buildInfo('Place of Origin', artwork.placeOfOrigin),

                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 20),

                  // Bagian deskripsi artwork.
                  Text(
                    'About this Artwork',
                    style: AppTextStyles.sectionHeading.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Package flutter_html digunakan untuk merender
                  // deskripsi yang mengandung format HTML.
                  Html(
                    data: artwork.description,
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(14),
                        lineHeight: LineHeight(1.6),
                        color: theme.colorScheme.onSurface,
                      ),
                      "p": Style(
                        margin: Margins.only(bottom: 12),
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk menampilkan satu informasi artwork.
  Widget _buildInfo(String label, String? value) {
    // Menyembunyikan informasi jika null, kosong,
    // atau diawali dengan teks "unknown".
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase().startsWith('unknown')) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label informasi, misalnya Date atau Medium.
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),

          // Nilai informasi artwork.
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}