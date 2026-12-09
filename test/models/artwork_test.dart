import 'package:flutter_test/flutter_test.dart';
import 'package:artory_2009/models/artwork.dart';

void main() {
  group('Artwork.fromJson', () {
    test('should parse JSON data correctly', () {
      final json = {
        'id': 123,
        'title': 'The Starry Night',
        'artist_title': 'Vincent van Gogh',
        'date_display': '1889',
        'medium_display': 'Oil on canvas',
        'image_id': 'abc123',
        'description': 'A famous painting.',
        'place_of_origin': 'France',
      };

      final artwork = Artwork.fromJson(json);

      expect(artwork.id, 123);
      expect(artwork.title, 'The Starry Night');
      expect(artwork.artist, 'Vincent van Gogh');
      expect(artwork.date, '1889');
      expect(artwork.medium, 'Oil on canvas');
      expect(artwork.imageId, 'abc123');
      expect(artwork.description, 'A famous painting.');
      expect(artwork.placeOfOrigin, 'France');
    });

    test('should use default values when JSON fields are missing', () {
      final artwork = Artwork.fromJson({});

      expect(artwork.id, 0);
      expect(artwork.title, 'Untitled');
      expect(artwork.artist, 'Unknown Artist');
      expect(artwork.date, 'Unknown Date');
      expect(artwork.medium, 'Unknown Medium');
      expect(artwork.imageId, '');
      expect(artwork.description, 'No description available.');
      expect(artwork.placeOfOrigin, isNull);
    });
  });

  test('should generate correct image URL', () {
    const artwork = Artwork(
      id: 123,
      title: 'The Starry Night',
      artist: 'Vincent van Gogh',
      date: '1889',
      medium: 'Oil on canvas',
      imageId: 'abc123',
      description: 'A famous painting.',
    );

    expect(
      artwork.imageUrl,
      'https://www.artic.edu/iiif/2/abc123/full/843,/0/default.jpg',
    );
  });
}