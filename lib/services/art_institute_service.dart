import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/artwork.dart';

class ArtInstituteService {
  static const String baseUrl = 'https://api.artic.edu/api/v1';

  Future<List<Artwork>> fetchArtworks({
    int limit = 20,
    int page = 1,
  }) async {
    final offset = (page - 1) * limit;

    final url = Uri.https(
      'api.artic.edu',
      '/api/v1/artworks/search',
      {
        'params': jsonEncode({
          'query': {
            'exists': {
              'field': 'image_id',
            },
          },
          'from': offset,
          'size': limit,
          'fields': [
            'id',
            'title',
            'artist_title',
            'date_display',
            'medium_display',
            'image_id',
            'description',
            'place_of_origin',
          ],
        }),
      },
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'AIC-User-Agent':
              'Artory (contact: amelianiisrina@gmail.com)',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData =
            jsonDecode(response.body);

        final List<dynamic> artworkList = jsonData['data'] ?? [];

        debugPrint('HALAMAN: $page');
        debugPrint('JUMLAH ARTWORK: ${artworkList.length}');

        return artworkList
            .map((item) => Artwork.fromJson(item))
            .toList();
      } else {
        throw Exception(
          'Failed to load artworks. '
          'Status: ${response.statusCode}. '
          'Response: ${response.body}',
        );
      }
    } on TimeoutException {
      throw Exception(
        'Koneksi terlalu lama. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw Exception(
        'Tidak dapat terhubung ke server.',
      );
    } on FormatException {
      throw Exception(
        'Format data dari server tidak valid.',
      );
    }
  }
}