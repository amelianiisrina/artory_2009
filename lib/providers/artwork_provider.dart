import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/artwork.dart';
import '../services/art_institute_service.dart';
import '../services/database_service.dart';

class ArtworkProvider extends ChangeNotifier {
  final ArtInstituteService _service = ArtInstituteService();
  final DatabaseService _database = DatabaseService.instance;

  List<Artwork> _artworks = [];
  List<Artwork> _favorites = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Artwork> get artworks => _artworks;
  List<Artwork> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadArtworks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _artworks = await _service.fetchArtworks();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst(
        RegExp(r'^(Exception:\s*)+'),
        '',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      _favorites = [];
      notifyListeners();
      return;
    }

    _favorites = [];
    notifyListeners();

    final favorites = await _database.getFavorites(userId);

    // Pastikan akun belum berganti selama proses pemuatan.
    if (FirebaseAuth.instance.currentUser?.uid != userId) {
      return;
    }

    _favorites = favorites;
    notifyListeners();
  }

  bool isFavorite(int artworkId) {
    return _favorites.any((artwork) => artwork.id == artworkId);
  }

  Future<void> toggleFavorite(Artwork artwork) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) return;

    if (isFavorite(artwork.id)) {
      await _database.deleteFavorite(artwork.id, userId);
      _favorites.removeWhere((item) => item.id == artwork.id);
    } else {
      await _database.insertFavorite(artwork, userId);
      _favorites.add(artwork);
    }

    notifyListeners();
  }
}