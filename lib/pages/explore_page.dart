import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/artwork_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

import '../widgets/artwork_card.dart';
import '../widgets/quiz_promo_card.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  // Controller untuk membaca dan mengatur isi kolom pencarian.
  final TextEditingController _searchController =
      TextEditingController();

  // Controller untuk memantau posisi scroll pada grid artwork.
  final ScrollController _gridScrollController = ScrollController();

  // Mengatur apakah kartu promosi quiz ditampilkan dalam ukuran compact.
  bool _isQuizCompact = false;

  // Menyimpan kata kunci pencarian yang dimasukkan pengguna.
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Memasang listener agar posisi scroll dapat dipantau.
    _gridScrollController.addListener(_handleGridScroll);
  }

  @override
  void dispose() {
    // Melepaskan controller untuk mencegah kebocoran resource.
    _searchController.dispose();
    _gridScrollController.dispose();
    super.dispose();
  }

  // Dipanggil setiap kali posisi scroll berubah.
  void _handleGridScroll() {
    // Memastikan ScrollController sudah terhubung ke scrollable widget.
    if (!_gridScrollController.hasClients) return;

    // Mengambil jarak scroll dari posisi paling atas.
    final offset = _gridScrollController.offset;

    // Quiz menjadi compact ketika pengguna scroll lebih dari 40 pixel.
    final shouldCompact = offset > 40;

    // setState hanya dipanggil jika status compact berubah.
    if (shouldCompact != _isQuizCompact) {
      setState(() {
        _isQuizCompact = shouldCompact;
      });
    }

    // Ambil data berikutnya saat mendekati bagian bawah grid.
    final position = _gridScrollController.position;

    // extentAfter adalah jarak yang masih tersisa
    // antara posisi scroll sekarang dan akhir konten.
    // Jika kurang dari 500 pixel, minta halaman data berikutnya.
    if (position.extentAfter < 500) {
      context.read<ArtworkProvider>().loadMoreArtworks();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Consumer mendengarkan perubahan state ArtworkProvider.
    // UI di dalam builder dibangun ulang ketika Provider memberi notifikasi.
    return Consumer<ArtworkProvider>(
      builder: (context, provider, child) {
        final theme = Theme.of(context);

        // Menampilkan loading saat data pertama kali dimuat.
        if (provider.isLoading && provider.artworks.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Menampilkan pesan error dan tombol retry
        // jika pengambilan data pertama gagal.
        if (provider.errorMessage != null &&
            provider.artworks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Oops! Something went wrong.',
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  provider.errorMessage!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: SizedBox(
                    width: 120,
                    child: ElevatedButton(
                      onPressed: provider.loadArtworks,
                      child: const Text('Try Again'),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Menampilkan pesan jika tidak ada data artwork.
        if (provider.artworks.isEmpty) {
          return const Center(
            child: Text('No artworks found.'),
          );
        }

        // Normalisasi kata kunci agar pencarian tidak
        // terpengaruh spasi di awal/akhir dan huruf besar/kecil.
        final query = _searchQuery.trim().toLowerCase();

        // Melakukan pencarian lokal berdasarkan judul atau nama seniman.
        // Data yang dicari hanya artwork yang sudah tersedia di Provider.
        final filteredArtworks = provider.artworks.where((artwork) {
          return artwork.title.toLowerCase().contains(query) ||
              artwork.artist.toLowerCase().contains(query);
        }).toList();

        return Column(
          children: [
            // SEARCH BAR
            // Search bar tetap berada di atas dan tidak ikut scroll.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _searchController,

                style: AppTextStyles.body.copyWith(
                  color: AppColors.deepPlum,
                ),
                cursorColor: AppColors.deepPlum,

                // Memperbarui kata kunci setiap kali pengguna mengetik.
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search artworks or artists...',
                  hintStyle: AppTextStyles.caption.copyWith(
                    color: AppColors.secondaryText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.deepPlum,
                  ),

                  // Tombol clear hanya muncul jika pencarian tidak kosong.
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            // Mengosongkan isi TextField dan kata kunci.
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          icon: const Icon(Icons.close),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.lavender,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.deepPlum,
                    ),
                  ),
                ),
              ),
            ),

            // Kartu promosi quiz menerima status compact
            // berdasarkan posisi scroll pengguna.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: QuizPromoCard(
                isCompact: _isQuizCompact,
              ),
            ),

            // Expanded memberikan sisa ruang layar untuk area grid.
            Expanded(
              child: CustomScrollView(
                controller: _gridScrollController,
                slivers: [
                  // Menampilkan empty state jika tidak ada hasil pencarian.
                  if (filteredArtworks.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: AppColors.secondaryText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No artworks found',
                              style: AppTextStyles.sectionHeading,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try another title or artist.',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    // SliverGrid menampilkan artwork dalam bentuk grid
                    // yang menjadi bagian dari CustomScrollView.
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 4, 16, 16,
                      ),
                      sliver: SliverGrid(
                        // Membuat item grid berdasarkan index.
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final artwork = filteredArtworks[index];

                            return ArtworkCard(
                              artwork: artwork,

                              // Memeriksa apakah artwork sudah difavoritkan.
                              isFavorite: provider.isFavorite(artwork.id),
                            );
                          },
                          childCount: filteredArtworks.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 20,
                          childAspectRatio: 0.65,
                        ),
                      ),
                    ),

                  // Indikator loading ketika halaman berikutnya sedang dimuat.
                  if (provider.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )

                  // Menampilkan error jika pengambilan halaman berikutnya gagal.
                  else if (provider.loadMoreError != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              'Could not load more artworks.',
                              style: AppTextStyles.caption.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              // Mengulang pengambilan halaman berikutnya.
                              onPressed: provider.loadMoreArtworks,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    )

                  // Menampilkan penanda jika seluruh data sudah dimuat.
                  else if (!provider.hasMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'You have reached the end of the collection.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}