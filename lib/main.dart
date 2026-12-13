import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'providers/theme_provider.dart';

// Entry point aplikasi Flutter.
// async digunakan karena proses inisialisasi Firebase
// perlu menunggu operasi asynchronous selesai.
Future<void> main() async {
  // Memastikan Flutter binding siap sebelum menjalankan
  // operasi asynchronous yang membutuhkan Flutter engine.
  WidgetsFlutterBinding.ensureInitialized();

  // Menginisialisasi Firebase menggunakan konfigurasi
  // yang sesuai dengan platform tempat aplikasi dijalankan.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Menjalankan aplikasi sekaligus menyediakan Provider
  // yang dapat diakses oleh seluruh widget di bawahnya.
  runApp(
    MultiProvider(
      providers: [
        // Menyediakan ThemeProvider untuk mengelola
        // status Light Mode dan Dark Mode.
        ChangeNotifierProvider(
          create: (context) => ThemeProvider(),
        ),
      ],
      // Widget utama aplikasi Artory.
      child: const ArtoryApp(),
    ),
  );
}