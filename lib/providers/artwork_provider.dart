import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/artwork.dart';
import '../services/art_institute_service.dart';
import '../services/database_service.dart';

// Mengelola state data artwork dan favorit agar dapat digunakan oleh UI.
class ArtworkProvider extends ChangeNotifier {
  // Service untuk mengambil data dari API dan database SQLite.
  final ArtInstituteService _service = ArtInstituteService();
  final DatabaseService _database = DatabaseService.instance;

  // Jumlah artwork yang diambil dalam setiap halaman.
  static const int _pageSize = 20;

  // Menyimpan daftar seluruh artwork dan artwork favorit.
  List<Artwork> _artworks = [];
  List<Artwork> _favorites = [];

  // State untuk proses loading dan pagination.
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  // Menyimpan nomor halaman API yang sedang digunakan.
  int _currentPage = 1;

  // Menyimpan pesan error untuk pemuatan awal dan pemuatan berikutnya.
  String? _errorMessage;
  String? _loadMoreError;

  // Getter agar halaman lain dapat mengakses state tanpa mengubahnya secara langsung.
  List<Artwork> get artworks => _artworks;
  List<Artwork> get favorites => _favorites;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  // Mengambil data artwork dari halaman pertama API.
  Future<void> loadArtworks() async {
    // Mencegah pemuatan awal berjalan berulang secara bersamaan.
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _loadMoreError = null;
    _currentPage = 1;
    _hasMore = true;

    // Memberi tahu UI bahwa state loading telah berubah.
    notifyListeners();

    try {
      final newArtworks = await _service.fetchArtworks(
        limit: _pageSize,
        page: 1,
      );

      _artworks = newArtworks;

      // Jika jumlah data kurang dari batas halaman, berarti tidak ada halaman berikutnya.
      _hasMore = newArtworks.length == _pageSize;
    } catch (e) {
      // Menyimpan pesan error agar dapat ditampilkan oleh UI.
      _errorMessage = e.toString().replaceFirst(
        RegExp(r'^(Exception:\s*)+'),
        '',
      );
    } finally {
      // Mematikan loading dan memperbarui UI setelah proses selesai.
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengambil halaman berikutnya untuk fitur infinite scroll.
  Future<void> loadMoreArtworks() async {
    // Menghentikan proses jika masih loading, data sudah habis,
    // atau daftar artwork masih kosong.
    if (_isLoading ||
        _isLoadingMore ||
        !_hasMore ||
        _artworks.isEmpty) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;

    notifyListeners();

    // Menentukan nomor halaman berikutnya.
    final nextPage = _currentPage + 1;

    try {
      final newArtworks = await _service.fetchArtworks(
        limit: _pageSize,
        page: nextPage,
      );

      // Mengumpulkan ID artwork yang sudah ada untuk mencegah duplikasi.
      final existingIds = _artworks.map((artwork) => artwork.id).toSet();

      final uniqueArtworks = newArtworks.where(
        (artwork) => !existingIds.contains(artwork.id),
      ).toList();

      // Menambahkan artwork baru ke daftar yang sudah ada.
      _artworks.addAll(uniqueArtworks);

      _currentPage = nextPage;

      // Memeriksa apakah masih tersedia halaman berikutnya.
      _hasMore = newArtworks.length == _pageSize;
    } catch (e) {
      _loadMoreError = e.toString().replaceFirst(
        RegExp(r'^(Exception:\s*)+'),
        '',
      );
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Mengambil daftar favorit berdasarkan UID pengguna yang sedang login.
  Future<void> loadFavorites() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    // Jika tidak ada pengguna yang login, kosongkan daftar favorit.
    if (userId == null) {
      _favorites = [];
      notifyListeners();
      return;
    }

    _favorites = [];
    notifyListeners();

    // Mengambil data favorit dari SQLite berdasarkan UID pengguna.
    final favorites = await _database.getFavorites(userId);

    // Memastikan hasil pemuatan masih milik pengguna yang sedang login.
    // Mencegah data pengguna sebelumnya masuk ke state pengguna lain.
    if (FirebaseAuth.instance.currentUser?.uid != userId) {
      return;
    }

    _favorites = favorites;
    notifyListeners();
  }

  // Memeriksa apakah suatu artwork sudah masuk ke daftar favorit.
  bool isFavorite(int artworkId) {
    return _favorites.any((artwork) => artwork.id == artworkId);
  }

  // Menambahkan atau menghapus artwork dari daftar favorit.
  Future<void> toggleFavorite(Artwork artwork) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    // Favorit hanya dapat dikelola jika pengguna sudah login.
    if (userId == null) return;

    if (isFavorite(artwork.id)) {
      // Jika sudah favorit, hapus dari SQLite dan state aplikasi.
      await _database.deleteFavorite(artwork.id, userId);
      _favorites.removeWhere((item) => item.id == artwork.id);
    } else {
      // Jika belum favorit, simpan ke SQLite dan state aplikasi.
      await _database.insertFavorite(artwork, userId);
      _favorites.add(artwork);
    }

    // Memperbarui UI setelah perubahan data favorit berhasil.
    notifyListeners();
  }
}