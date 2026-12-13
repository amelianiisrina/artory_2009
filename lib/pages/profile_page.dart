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
    // Mengambil konfigurasi tema dan informasi pengguna yang sedang login.
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PROFILE HEADER
          // Menampilkan identitas aplikasi dan email pengguna.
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
                // Operator ?? menggunakan teks alternatif jika email bernilai null.
                Text(
                  user?.email ?? 'Your personal art space',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),

          // PREFERENCES
          _buildSectionTitle(context, 'PREFERENCES'),

          // Consumer mendengarkan perubahan pada ThemeProvider.
          // Widget di dalam builder akan dibangun ulang ketika state berubah.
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

                // Nilai switch mengikuti state Dark Mode dari Provider.
                value: themeProvider.isDarkMode,

                // Memanggil toggleTheme ketika pengguna mengubah switch.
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
              // Menampilkan dialog informasi aplikasi.
              showAboutDialog(
                context: context,
                applicationName: 'Artory',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    '© 2026 Artory. All rights reserved.',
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
              // Menampilkan dialog konfirmasi sebelum logout.
              // Hasil dialog berupa true, false, atau null.
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Log Out'),
                  content: const Text(
                    'Are you sure you want to log out?',
                  ),
                  actions: [
                    TextButton(
                      // Mengembalikan false jika pengguna membatalkan.
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      // Mengembalikan true jika pengguna menyetujui.
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Log Out'),
                    ),
                  ],
                ),
              );

              // Logout hanya dijalankan jika pengguna memilih Log Out.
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

  // Helper untuk membuat judul setiap bagian agar tidak perlu
  // menulis struktur widget yang sama berulang kali.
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

  // Helper untuk membuat item menu dengan tampilan yang konsisten.
  // Parameter required wajib diberikan, sedangkan iconColor bersifat opsional.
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
        // Menggunakan warna khusus jika tersedia, selain itu memakai warna tema.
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

      // Menjalankan callback yang diberikan ketika item ditekan.
      onTap: onTap,
    );
  }
}