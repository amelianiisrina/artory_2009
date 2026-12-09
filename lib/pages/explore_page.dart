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
  final TextEditingController _searchController =
      TextEditingController();

  final ScrollController _gridScrollController = ScrollController();

  bool _isQuizCompact = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _gridScrollController.addListener(_handleGridScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _gridScrollController.dispose();
    super.dispose();
  }

  void _handleGridScroll() {
    if (!_gridScrollController.hasClients) return;

    final offset = _gridScrollController.offset;
    final shouldCompact = offset > 40;

    if (shouldCompact != _isQuizCompact) {
      setState(() {
        _isQuizCompact = shouldCompact;
      });
    }

    // Ambil data berikutnya saat mendekati bagian bawah grid.
    final position = _gridScrollController.position;

    if (position.extentAfter < 500) {
      context.read<ArtworkProvider>().loadMoreArtworks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ArtworkProvider>(
      builder: (context, provider, child) {
        final theme = Theme.of(context);

        if (provider.isLoading && provider.artworks.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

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
                ElevatedButton(
                  onPressed: provider.loadArtworks,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        if (provider.artworks.isEmpty) {
          return const Center(
            child: Text('No artworks found.'),
          );
        }

        final query = _searchQuery.trim().toLowerCase();

        final filteredArtworks = provider.artworks.where((artwork) {
          return artwork.title.toLowerCase().contains(query) ||
              artwork.artist.toLowerCase().contains(query);
        }).toList();

        return Column(
          children: [
            // Search bar tetap berada di atas.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: TextField(
                controller: _searchController,

                style: AppTextStyles.body.copyWith(
                  color: AppColors.deepPlum,
                ),
                cursorColor: AppColors.deepPlum,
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
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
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

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: QuizPromoCard(
                isCompact: _isQuizCompact,
              ),
            ),

            Expanded(
              child: CustomScrollView(
                controller: _gridScrollController,
                slivers: [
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
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        16, 4, 16, 16,
                      ),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final artwork = filteredArtworks[index];

                            return ArtworkCard(
                              artwork: artwork,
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

                  // Indikator loading halaman berikutnya.
                  if (provider.isLoadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )

                  // Error saat mengambil halaman berikutnya.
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
                              onPressed: provider.loadMoreArtworks,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    )

                  // Penanda bahwa data sudah habis.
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