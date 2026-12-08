import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../providers/artwork_provider.dart';

import '../models/artwork.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../pages/artwork_detail_page.dart';

class ArtworkCard extends StatelessWidget {
  final Artwork artwork;
  final bool isFavorite;

  const ArtworkCard({
    super.key,
    required this.artwork,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        final artworkProvider = context.read<ArtworkProvider>();

        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (
              context,
              animation,
              secondaryAnimation,
            ) =>
                ChangeNotifierProvider.value(
              value: artworkProvider,
              child: ArtworkDetailPage(artwork: artwork),
            ),
            transitionDuration: const Duration(milliseconds: 500),
            reverseTransitionDuration: const Duration(milliseconds: 500),
            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Hero(
                    tag: 'artwork-${artwork.id}',
                    child: artwork.imageUrl.isEmpty
                        ? Container(
                            color: AppColors.lavender,
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                              ),
                            ),
                          )
                        : Image.network(
                            artwork.imageUrl,
                            headers: {
                              'AIC-User-Agent':
                                  'Artory (contact: amelianiisrina@gmail.com)',
                            },
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (
                              context,
                              child,
                              loadingProgress,
                            ) {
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
                            errorBuilder: (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return Container(
                                color: AppColors.lavender,
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                if (isFavorite)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: AppColors.berry,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            artwork.title,
            style: AppTextStyles.cardTitle.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            artwork.artist,
            style: AppTextStyles.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}