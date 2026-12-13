import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/app_text_styles.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Key untuk mengidentifikasi dan memvalidasi Form.
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengambil dan mengelola input pengguna.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Mengatur status loading dan visibilitas password.
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    // Melepaskan controller ketika widget tidak lagi digunakan
    // agar tidak menyebabkan kebocoran resource.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Memproses login menggunakan Firebase Authentication.
  Future<void> _login() async {
    // Memeriksa seluruh validator pada Form.
    // Jika ada input tidak valid, proses login dihentikan.
    if (!_formKey.currentState!.validate()) return;

    // Mengubah status tombol menjadi loading selama proses login.
    setState(() {
      _isLoading = true;
    });

    try {
      // Mengirim email dan password ke Firebase Authentication.
      // trim() menghapus spasi di awal dan akhir email.
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // AuthGate otomatis menampilkan HomePage
      // setelah status autentikasi berubah.
    } on FirebaseAuthException catch (e) {
      // Memastikan widget masih terpasang sebelum menggunakan context.
      if (!mounted) return;

      // Menyesuaikan pesan error berdasarkan kode dari Firebase.
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'Check your internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }

      // Menampilkan pesan error kepada pengguna.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      // Menangani error lain di luar FirebaseAuthException.
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      // Tetap mengembalikan status loading setelah proses selesai,
      // baik login berhasil maupun gagal.
      // mounted memastikan widget masih ada sebelum setState.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil warna berdasarkan tema aplikasi yang sedang aktif.
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final secondaryTextColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              // Menghubungkan Form dengan GlobalKey agar
              // validator dapat dijalankan melalui _formKey.
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: Text(
                      'Welcome to Artory',
                      style: AppTextStyles.sectionHeading.copyWith(
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Center(
                    child: Text(
                      'Discover art and explore your creativity.',
                      style: AppTextStyles.caption.copyWith(
                        color: secondaryTextColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 40),

                  Text(
                    'Email',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextFormField(
                    // Menghubungkan input email dengan controller.
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      hintStyle: TextStyle(color: secondaryTextColor),
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: secondaryTextColor,
                      ),
                      errorStyle: TextStyle(
                        color: theme.colorScheme.error,
                      ),
                    ),

                    // Validator memeriksa apakah email kosong
                    // atau tidak sesuai pola format email sederhana.
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required.';
                      }
                      if (!RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(value.trim())) {
                        return 'Enter a valid email address.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Password',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _passwordController,

                    // Menyembunyikan atau menampilkan karakter password.
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      hintStyle: TextStyle(color: secondaryTextColor),
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: secondaryTextColor,
                      ),
                      errorStyle: TextStyle(
                        color: theme.colorScheme.error,
                      ),

                      // Tombol untuk mengubah visibilitas password.
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: secondaryTextColor,
                        ),
                      ),
                    ),

                    // Password wajib diisi sebelum login diproses.
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      // Tombol dinonaktifkan selama proses login.
                      onPressed: _isLoading ? null : _login,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Log In'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: TextButton(
                      // Membuka halaman Register menggunakan Navigator.
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RegisterPage(),
                          ),
                        );
                      },
                      child: const Text(
                        "Don't have an account? Sign Up",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}