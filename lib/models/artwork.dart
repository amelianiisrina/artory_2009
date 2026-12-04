class Artwork {
  final int id;
  final String title;
  final String artist;
  final String date;
  final String medium;
  final String imageId;
  final String description;
  final String? placeOfOrigin;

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

  factory Artwork.fromJson(Map<String, dynamic> json) {
    return Artwork(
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

  String get imageUrl {
    if (imageId.isEmpty) {
      return '';
    }

    return 'https://www.artic.edu/iiif/2/$imageId/full/843,/0/default.jpg';
  }
}