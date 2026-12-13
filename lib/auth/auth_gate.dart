import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../pages/login_page.dart';
import '../pages/home_page.dart';
import '../providers/artwork_provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Mendengarkan perubahan status autentikasi Firebase,
    // seperti pengguna login atau logout.
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Menampilkan loading selama menunggu status autentikasi
        // pertama kali diperiksa oleh Firebase.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Mengambil data pengguna dari hasil stream.
        final user = snapshot.data;

        // Jika tidak ada pengguna yang sedang login,
        // arahkan tampilan ke halaman Login.
        if (user == null) {
          return const LoginPage();
        }

        // Jika pengguna sudah login, sediakan ArtworkProvider
        // untuk HomePage dan seluruh widget di bawahnya.
        return ChangeNotifierProvider(
          // UID menjadi key agar subtree dibuat ulang
          // ketika pengguna yang login berubah.
          key: ValueKey(user.uid),
          create: (context) => ArtworkProvider(),
          child: const HomePage(),
        );
      },
    );
  }
}