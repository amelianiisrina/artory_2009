import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/artwork.dart';
import '../services/art_institute_service.dart';
import '../services/database_service.dart';

class ArtworkProvider extends ChangeNotifier {
  final ArtInstituteService _service = ArtInstituteService();
  final DatabaseService _database = DatabaseService.instance;

  static const int _pageSize = 20;

  List<Artwork> _artworks = [];
  List<Artwork> _favorites = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  int _currentPage = 1;

  String? _errorMessage;
  String? _loadMoreError;

  List<Artwork> get artworks => _artworks;
  List<Artwork> get favorites => _favorites;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  Future<void> loadArtworks() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _loadMoreError = null;
    _currentPage = 1;
    _hasMore = true;

    notifyListeners();

    try {
      final newArtworks = await _service.fetchArtworks(
        limit: _pageSize,
        page: 1,
      );

      _artworks = newArtworks;
      _hasMore = newArtworks.length == _pageSize;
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

  Future<void> loadMoreArtworks() async {
    if (_isLoading ||
        _isLoadingMore ||
        !_hasMore ||
        _artworks.isEmpty) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;

    notifyListeners();

    final nextPage = _currentPage + 1;

    try {
      final newArtworks = await _service.fetchArtworks(
        limit: _pageSize,
        page: nextPage,
      );

      final existingIds = _artworks.map((artwork) => artwork.id).toSet();

      final uniqueArtworks = newArtworks.where(
        (artwork) => !existingIds.contains(artwork.id),
      ).toList();

      _artworks.addAll(uniqueArtworks);

      _currentPage = nextPage;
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