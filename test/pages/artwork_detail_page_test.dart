
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:artory_2009/models/artwork.dart';
import 'package:artory_2009/pages/artwork_detail_page.dart';
import 'package:artory_2009/providers/artwork_provider.dart';

void main() {
  const artwork = Artwork(
    id: 123,
    title: 'The Starry Night',
    artist: 'Vincent van Gogh',
    date: '1889',
    medium: 'Oil on canvas',
    imageId: '',
    description: 'A famous painting.',
    placeOfOrigin: 'France',
  );

  Widget createTestWidget(Artwork testArtwork) {
    return ChangeNotifierProvider(
      create: (_) => ArtworkProvider(),
      child: MaterialApp(
        home: ArtworkDetailPage(artwork: testArtwork),
      ),
    );
  }

  testWidgets('should display artwork title and artist',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(artwork));

    expect(find.text('The Starry Night'), findsWidgets);
    expect(find.text('Vincent van Gogh'), findsOneWidget);
  });

  testWidgets('should display artwork information',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(artwork));

    expect(find.text('1889'), findsOneWidget);
    expect(find.text('Oil on canvas'), findsOneWidget);
    expect(find.text('France'), findsOneWidget);
  });

  testWidgets('should display artwork description',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget(artwork));

    expect(find.text('A famous painting.'), findsOneWidget);
  });

  testWidgets('should hide unavailable artwork information',
      (WidgetTester tester) async {
    const incompleteArtwork = Artwork(
      id: 456,
      title: 'Untitled Artwork',
      artist: 'Unknown Artist',
      date: 'Unknown Date',
      medium: 'Unknown Medium',
      imageId: '',
      description: 'No description available.',
      placeOfOrigin: null,
    );

    await tester.pumpWidget(
      createTestWidget(incompleteArtwork),
    );

    expect(find.text('Unknown Date'), findsNothing);
    expect(find.text('Unknown Medium'), findsNothing);
    expect(find.text('Place of Origin'), findsNothing);
  });
}