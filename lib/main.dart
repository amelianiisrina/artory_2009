import 'package:provider/provider.dart';
import 'providers/artwork_provider.dart';

import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import 'theme/app_text_styles.dart';

import 'models/artwork.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ArtworkProvider(),
      child: const ArtoryApp(),
    ),
  );
}

class ArtoryApp extends StatelessWidget {
  const ArtoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Artory',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    final artworkProvider = context.read<ArtworkProvider>();

    Future.microtask(() {
      artworkProvider.loadArtworks();
    });
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artory'),
      ),
      body: Consumer<ArtworkProvider>(
        builder: (context, provider, child) {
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
                    style: AppTextStyles.sectionHeading,
                  ),
                  const SizedBox(height: 12),
                  Text(provider.errorMessage!),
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

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 20,
              childAspectRatio: 0.65,
            ),
            itemCount: provider.artworks.length,
            itemBuilder: (context, index) {
              final artwork = provider.artworks[index];

              if (index == 0) {
                debugPrint('IMAGE URL PERTAMA: ${artwork.imageUrl}');
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: artwork.imageUrl.isEmpty
                          ? Container(
                              color: AppColors.lavender,
                              child: const Center(
                                child: Icon(Icons.image_not_supported),
                              ),
                            )
                          : Image.network(
                              artwork.imageUrl,
                              headers: {
                                'AIC-User-Agent': 'Artory (contact: amelianiisrina@gmail.com)',
                              },
                              width: double.infinity,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) {
                                  return child;
                                }

                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint('GAGAL MEMUAT GAMBAR: $error');

                                return Container(
                                  color: AppColors.lavender,
                                  child: const Center(
                                    child: Icon(Icons.broken_image_outlined),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    artwork.title,
                    style: AppTextStyles.cardTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    artwork.artist,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}