import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth/auth_gate.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';

class ArtoryApp extends StatelessWidget {
  const ArtoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Consumer mendengarkan perubahan state ThemeProvider.
    // Widget di dalam builder akan dibangun ulang ketika
    // ThemeProvider memanggil notifyListeners().
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Artory',

          // Menghilangkan banner DEBUG di pojok aplikasi.
          debugShowCheckedModeBanner: false,

          // Menentukan konfigurasi tampilan Light Mode dan Dark Mode.
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,

          // Memilih tema berdasarkan status dari ThemeProvider.
          themeMode: themeProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,

          // AuthGate menentukan halaman berdasarkan
          // status autentikasi pengguna.
          home: const AuthGate(),
        );
      },
    );
  }
}