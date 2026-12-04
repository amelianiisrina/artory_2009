import 'package:flutter/material.dart';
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
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    _favorites = await _database.getFavorites();
    notifyListeners();
  }

  bool isFavorite(int artworkId) {
    return _favorites.any((artwork) => artwork.id == artworkId);
  }

  Future<void> toggleFavorite(Artwork artwork) async {
    if (isFavorite(artwork.id)) {
      await _database.deleteFavorite(artwork.id);
      _favorites.removeWhere((item) => item.id == artwork.id);
    } else {
      await _database.insertFavorite(artwork);
      _favorites.add(artwork);
    }

    notifyListeners();
  }
}