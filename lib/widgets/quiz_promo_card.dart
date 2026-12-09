import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/guess_the_artwork_page.dart';
import '../providers/artwork_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class QuizPromoCard extends StatelessWidget {
  final bool isCompact;

  const QuizPromoCard({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final artworkProvider = context.read<ArtworkProvider>();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ChangeNotifierProvider.value(
                value: artworkProvider,
                child: const GuessTheArtworkPage(),
              );
            },
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: isCompact ? 12 : 20,
        ),
        decoration: BoxDecoration(
          color: AppColors.deepPlum,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isCompact
                    ? Row(
                        key: const ValueKey('compact'),
                        children: [
                          Expanded(
                            child: Text(
                              'Guess the Artwork',
                              style: AppTextStyles.sectionHeading.copyWith(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      )
                    : Column(
                        key: const ValueKey('expanded'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ARTORY MINI GAME',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white70,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Guess the Artwork',
                            style: AppTextStyles.sectionHeading.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'How well do you know the world of art?',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'PLAY NOW  →',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.deepPlum,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isCompact ? 0 : 76,
              child: isCompact
                  ? const SizedBox.shrink()
                  : const Icon(
                      Icons.palette_outlined,
                      color: Colors.white,
                      size: 64,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}