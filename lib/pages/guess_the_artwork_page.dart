import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/artwork.dart';
import '../providers/artwork_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'quiz_game_page.dart';

class GuessTheArtworkPage extends StatefulWidget {
  const GuessTheArtworkPage({super.key});

  @override
  State<GuessTheArtworkPage> createState() =>
      _GuessTheArtworkPageState();
}

class _GuessTheArtworkPageState
    extends State<GuessTheArtworkPage> {
  Artwork? _featuredArtwork;
  bool _hasSelectedArtwork = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasSelectedArtwork) return;

    final artworks = context
        .read<ArtworkProvider>()
        .artworks
        .where((artwork) => artwork.imageId.isNotEmpty)
        .toList();

    if (artworks.isNotEmpty) {
      _featuredArtwork =
          artworks[Random().nextInt(artworks.length)];
    }

    _hasSelectedArtwork = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Artory Games',
          style: AppTextStyles.sectionHeading.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Featured artwork.
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: _featuredArtwork != null
                      ? Image.network(
                          _featuredArtwork!.imageUrl,
                          headers: {
                            'AIC-User-Agent':
                                'Artory (contact: amelianiisrina@gmail.com)',
                          },
                          fit: BoxFit.cover,
                          loadingBuilder:
                              (context, child, progress) {
                            if (progress == null) return child;

                            return Container(
                              color: AppColors.lavender
                                  .withValues(alpha: 0.35),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImageFallback();
                          },
                        )
                      : _buildImageFallback(),
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'A LITTLE ART CHALLENGE',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.berry,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'A Little Art\nChallenge.',
                style: AppTextStyles.pageHeading.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Think you know your art? '
                'Put your knowledge to the test.',
                style: AppTextStyles.body.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              Divider(
                color: theme.colorScheme.outlineVariant,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildGameInfo(
                      title: '10',
                      subtitle: 'Questions',
                      theme: theme,
                    ),
                  ),
                  Expanded(
                    child: _buildGameInfo(
                      title: 'Artist & Title',
                      subtitle: 'Question types',
                      theme: theme,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Divider(
                color: theme.colorScheme.outlineVariant,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const QuizGamePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepPlum,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Start Playing',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: AppColors.lavender.withValues(alpha: 0.35),
      child: const Center(
        child: Icon(
          Icons.palette_outlined,
          size: 80,
          color: AppColors.deepPlum,
        ),
      ),
    );
  }

  Widget _buildGameInfo({
    required String title,
    required String subtitle,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.sectionHeading.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTextStyles.caption.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}