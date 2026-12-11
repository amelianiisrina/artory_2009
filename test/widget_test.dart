import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:artory_2009/models/artwork.dart';
import 'package:artory_2009/widgets/artwork_card.dart';

void main() {
  const artwork = Artwork(
    id: 123,
    title: 'The Starry Night',
    artist: 'Vincent van Gogh',
    date: '1889',
    medium: 'Oil on canvas',
    imageId: '',
    description: 'A famous painting.',
  );

  Widget createTestWidget({bool isFavorite = false}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 200,
            height: 300,
            child: ArtworkCard(
              artwork: artwork,
              isFavorite: isFavorite,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('should display artwork title and artist',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.text('The Starry Night'), findsOneWidget);
    expect(find.text('Vincent van Gogh'), findsOneWidget);
  });

  testWidgets('should display placeholder when image is unavailable',
      (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());

    expect(find.byIcon(Icons.image_not_supported), findsOneWidget);
  });

  testWidgets('should display favorite icon when artwork is favorited',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      createTestWidget(isFavorite: true),
    );

    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
  
 testWidgets('should not display favorite icon when artwork is not favorited',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      createTestWidget(isFavorite: false),
    );

    expect(find.byIcon(Icons.favorite), findsNothing);
  });
}