import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/theme_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? theme.colorScheme.surface
                  : AppColors.deepPlum,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: isDark
                      ? AppColors.royalViolet
                      : AppColors.lavender,
                  child: Icon(
                    Icons.person_outline,
                    size: 40,
                    color: isDark
                        ? Colors.white
                        : AppColors.deepPlum,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Artory Explorer',
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your personal art space',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ACCOUNT
          _buildSectionTitle(context, 'ACCOUNT'),

          _buildMenuItem(
            context: context,
            icon: Icons.person_outline,
            title: 'Personal Information',
            subtitle: 'View your account details',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Personal Information'),
                  content: const Text(
                    'Your profile information will appear here '
                    'after account registration.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // PREFERENCES
          _buildSectionTitle(context, 'PREFERENCES'),

          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 4,
                ),
                secondary: Icon(
                  Icons.dark_mode_outlined,
                  color: theme.colorScheme.onSurface,
                ),
                title: Text(
                  'Dark Mode',
                  style: AppTextStyles.cardTitle.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Customize your app appearance',
                  style: AppTextStyles.caption.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                value: themeProvider.isDarkMode,
                onChanged: themeProvider.toggleTheme,
                activeTrackColor: theme.colorScheme.primary,
              );
            },
          ),

          const SizedBox(height: 24),

          // ABOUT
          _buildSectionTitle(context, 'ABOUT'),

          _buildMenuItem(
            context: context,
            icon: Icons.info_outline,
            title: 'About Artory',
            subtitle: 'Learn more about this application',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Artory',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    'An art discovery application.',
              );
            },
          ),

          const SizedBox(height: 24),

          // SESSION
          _buildSectionTitle(context, 'SESSION'),

          _buildMenuItem(
            context: context,
            icon: Icons.logout,
            title: 'Log Out',
            subtitle: 'Sign out of your account',
            iconColor: AppColors.berry,
            onTap: () async {
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Log Out'),
                  content: const Text(
                    'Are you sure you want to log out?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Log Out'),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                await FirebaseAuth.instance.signOut();
              }
            },
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              'ARTORY • Version 1.0.0',
              style: AppTextStyles.caption.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: AppTextStyles.caption.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 4,
      ),
      leading: Icon(
        icon,
        color: iconColor ?? theme.colorScheme.onSurface,
      ),
      title: Text(
        title,
        style: AppTextStyles.cardTitle.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}