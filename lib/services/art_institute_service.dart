import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/artwork.dart';

class ArtInstituteService {
  // Base URL API Art Institute of Chicago.
  static const String baseUrl = 'https://api.artic.edu/api/v1';

  // Mengambil daftar artwork dari API.
  // limit menentukan jumlah data per halaman,
  // sedangkan page menentukan halaman yang ingin diambil.
  Future<List<Artwork>> fetchArtworks({
    int limit = 20,
    int page = 1,
  }) async {
    // Menghitung posisi awal data berdasarkan halaman.
    // Contoh: page 1 = offset 0, page 2 = offset 20.
    final offset = (page - 1) * limit;

    // Membentuk URL endpoint beserta query parameter API.
    final url = Uri.https(
      'api.artic.edu',
      '/api/v1/artworks/search',
      {
        'params': jsonEncode({
          // Hanya mengambil artwork yang memiliki image_id,
          // agar data memiliki referensi gambar.
          'query': {
            'exists': {
              'field': 'image_id',
            },
          },

          // from menentukan posisi awal data,
          // size menentukan jumlah data yang diminta.
          'from': offset,
          'size': limit,

          // Membatasi field yang dikirim API agar
          // hanya mengambil informasi yang dibutuhkan aplikasi.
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
      // Mengirim HTTP GET request ke API.
      // Header AIC-User-Agent mengidentifikasi aplikasi.
      // Timeout membatasi waktu tunggu maksimal 15 detik.
      final response = await http.get(
        url,
        headers: {
          'AIC-User-Agent':
              'Artory (contact: amelianiisrina@gmail.com)',
        },
      ).timeout(const Duration(seconds: 15));

      // Status code 200 menandakan request berhasil.
      if (response.statusCode == 200) {
        // Mengubah response JSON dalam bentuk String
        // menjadi Map agar datanya dapat diakses.
        final Map<String, dynamic> jsonData =
            jsonDecode(response.body);

        // Mengambil daftar artwork dari key 'data'.
        // Jika nilainya null, gunakan list kosong.
        final List<dynamic> artworkList = jsonData['data'] ?? [];

        debugPrint('HALAMAN: $page');
        debugPrint('JUMLAH ARTWORK: ${artworkList.length}');

        // Mengubah setiap item JSON menjadi objek Artwork
        // menggunakan factory constructor fromJson().
        // toList() mengubah hasil map menjadi List<Artwork>.
        return artworkList
            .map((item) => Artwork.fromJson(item))
            .toList();
      } else {
        // Jika status code bukan 200, lempar exception
        // yang berisi informasi kegagalan request.
        throw Exception(
          'Failed to load artworks. '
          'Status: ${response.statusCode}. '
          'Response: ${response.body}',
        );
      }
    } on TimeoutException {
      // Menangani request yang melewati batas waktu.
      throw Exception(
        'Koneksi terlalu lama. Silakan coba lagi.',
      );
    } on http.ClientException {
      // Menangani masalah ketika berkomunikasi dengan server.
      throw Exception(
        'Tidak dapat terhubung ke server.',
      );
    } on FormatException {
      // Menangani kesalahan format ketika parsing JSON.
      throw Exception(
        'Format data dari server tidak valid.',
      );
    }
  }
}