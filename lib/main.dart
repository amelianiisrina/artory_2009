
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import 'theme/app_text_styles.dart';

void main() {
  runApp(const ArtoryApp());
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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artory'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Discover Art,',
              style: AppTextStyles.display,
            ),
            Text(
              'Collect Stories.',
              style: AppTextStyles.pageHeading,
            ),
            const SizedBox(height: 16),
            Text(
              'Explore the world of art with Artory.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 24),
            const Icon(
              Icons.palette_outlined,
              size: 48,
              color: AppColors.orchid,
            ),
          ],
        ),
      ),
    );
  }
}
