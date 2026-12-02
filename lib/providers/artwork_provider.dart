import 'package:flutter/material.dart';
import '../models/artwork.dart';
import '../services/art_institute_service.dart';

class ArtworkProvider extends ChangeNotifier {
  final ArtInstituteService _service = ArtInstituteService();

  List<Artwork> _artworks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Artwork> get artworks => _artworks;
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
}