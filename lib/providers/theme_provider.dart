import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ChangeNotifier digunakan untuk mengelola state tema
// dan memberi tahu widget ketika terjadi perubahan.
class ThemeProvider extends ChangeNotifier {
  // Menyimpan status tema.
  // Nilai awal false berarti aplikasi menggunakan Light Mode.
  bool _isDarkMode = false;

  // Getter untuk mengakses status tema dari luar class.
  bool get isDarkMode => _isDarkMode;

  // Constructor akan memuat preferensi tema yang tersimpan
  // ketika ThemeProvider pertama kali dibuat.
  ThemeProvider() {
    _loadTheme();
  }

  // Mengambil preferensi tema dari penyimpanan lokal.
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    // Membaca nilai boolean dengan key 'isDarkMode'.
    // Jika belum pernah disimpan, gunakan false (Light Mode).
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;

    // Memberi tahu widget yang mendengarkan Provider
    // bahwa state tema telah diperbarui.
    notifyListeners();
  }

  // Mengubah tema sekaligus menyimpan preferensi pengguna.
  Future<void> toggleTheme(bool value) async {
    // Memperbarui state tema.
    _isDarkMode = value;

    // Mengakses penyimpanan lokal SharedPreferences.
    final prefs = await SharedPreferences.getInstance();

    // Menyimpan status tema agar tetap digunakan
    // ketika aplikasi dibuka kembali.
    await prefs.setBool('isDarkMode', value);

    // Memberi tahu widget bahwa state telah berubah.
    notifyListeners();
  }
}