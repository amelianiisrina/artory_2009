import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/app_text_styles.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Key untuk mengidentifikasi dan memvalidasi Form.
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengambil input nama, email, dan password.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Mengatur status loading dan visibilitas password.
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    // Melepaskan seluruh controller ketika widget tidak digunakan.
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Memproses pembuatan akun menggunakan Firebase Authentication.
  Future<void> _register() async {
    // Memastikan seluruh input lolos validasi sebelum registrasi.
    if (!_formKey.currentState!.validate()) return;

    // Mengaktifkan loading selama proses registrasi.
    setState(() {
      _isLoading = true;
    });

    try {
      // Membuat akun baru menggunakan email dan password.
      // Firebase mengembalikan UserCredential berisi informasi akun.
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Menyimpan nama pengguna sebagai display name di Firebase.
      // Operator ?. memastikan method hanya dipanggil
      // jika credential.user tidak bernilai null.
      await credential.user?.updateDisplayName(
        _nameController.text.trim(),
      );

      // Memastikan widget masih terpasang sebelum menggunakan context.
      if (!mounted) return;

      // Memberikan notifikasi bahwa akun berhasil dibuat.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully!'),
        ),
      );

      // Kembali ke halaman Login setelah registrasi berhasil.
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      // Menangani error khusus dari Firebase Authentication.
      if (!mounted) return;

      // Menyesuaikan pesan berdasarkan kode error Firebase.
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Password must be at least 6 characters.';
          break;
        case 'network-request-failed':
          message = 'Check your internet connection.';
          break;
        default:
          message = e.message ?? 'Registration failed.';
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
      // Mengembalikan status loading setelah proses selesai,
      // baik registrasi berhasil maupun gagal.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil warna berdasarkan tema aplikasi yang aktif.
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final secondaryTextColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            // Menghubungkan Form dengan GlobalKey untuk validasi.
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Text(
                  'Join Artory',
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Join Artory and start your art journey.',
                  style: AppTextStyles.caption.copyWith(
                    color: secondaryTextColor,
                  ),
                ),

                const SizedBox(height: 32),

                _buildLabel('Full Name', textColor),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _buildInputDecoration(
                    hintText: 'Enter your name',
                    icon: Icons.person_outline,
                    theme: theme,
                  ),

                  // Nama wajib diisi dan tidak boleh hanya berisi spasi.
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _buildLabel('Email', textColor),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _buildInputDecoration(
                    hintText: 'Enter your email',
                    icon: Icons.email_outlined,
                    theme: theme,
                  ),

                  // Memeriksa apakah email kosong atau tidak
                  // sesuai pola format email yang digunakan.
                  validator: (value) {
                    final email = value?.trim() ?? '';

                    if (email.isEmpty) {
                      return 'Email is required.';
                    }

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s.]+(?:\.[^@\s.]+)*\.[A-Za-z]{2,}$',
                    ).hasMatch(email)) {
                      return 'Enter a valid email address.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _buildLabel('Password', textColor),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Create a password',
                    hintStyle: TextStyle(
                      color: secondaryTextColor,
                    ),
                    prefixIcon: Icon(
                      Icons.lock_outline,
                      color: secondaryTextColor,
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
                    errorStyle: TextStyle(
                      color: theme.colorScheme.error,
                    ),
                  ),

                  // Password wajib diisi dan minimal 6 karakter.
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required.';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    // Menonaktifkan tombol selama proses registrasi.
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Create Account'),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: TextButton(
                    // Kembali ke halaman sebelumnya, yaitu Login.
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Log In',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper untuk membuat label input dengan style yang konsisten.
  Widget _buildLabel(String label, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: AppTextStyles.cardTitle.copyWith(
          color: textColor,
        ),
      ),
    );
  }

  // Helper untuk membuat InputDecoration agar konfigurasi
  // hint, icon, dan error style tidak perlu ditulis berulang.
  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData icon,
    required ThemeData theme,
  }) {
    final secondaryTextColor = theme.colorScheme.onSurfaceVariant;

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: secondaryTextColor,
      ),
      prefixIcon: Icon(
        icon,
        color: secondaryTextColor,
      ),
      errorStyle: TextStyle(
        color: theme.colorScheme.error,
      ),
    );
  }
}