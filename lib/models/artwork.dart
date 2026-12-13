class Artwork {
  // Atribut untuk menyimpan informasi sebuah artwork.
  // final berarti nilainya tidak dapat diganti setelah objek dibuat.
  final int id;
  final String title;
  final String artist;
  final String date;
  final String medium;
  final String imageId;
  final String description;

  // Tanda ? berarti nilai boleh null.
  final String? placeOfOrigin;

  // Constructor untuk membuat objek Artwork.
  // Semua atribut wajib diisi kecuali placeOfOrigin.
  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.date,
    required this.medium,
    required this.imageId,
    required this.description,
    this.placeOfOrigin,
  });

  // Factory constructor untuk mengubah data JSON dari API
  // menjadi objek Artwork.
  factory Artwork.fromJson(Map<String, dynamic> json) {
    return Artwork(
      // Mengambil data berdasarkan nama key dari JSON.
      // Operator ?? memberikan nilai default jika data bernilai null.
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Untitled',
      artist: json['artist_title'] ?? 'Unknown Artist',
      date: json['date_display'] ?? 'Unknown Date',
      medium: json['medium_display'] ?? 'Unknown Medium',
      imageId: json['image_id'] ?? '',
      description: json['description'] ?? 'No description available.',
      placeOfOrigin: json['place_of_origin'],
    );
  }

  // Getter untuk membentuk URL gambar berdasarkan imageId.
  String get imageUrl {
    // Jika tidak ada imageId, kembalikan string kosong.
    if (imageId.isEmpty) {
      return '';
    }

    // Membentuk URL gambar menggunakan layanan IIIF dari Art Institute.
    return 'https://www.artic.edu/iiif/2/$imageId/full/843,/0/default.jpg';
  }
}