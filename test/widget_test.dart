import 'package:flutter_test/flutter_test.dart';
import 'package:artory_2009/main.dart';

void main() {
  testWidgets('Artory displays its home page', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtoryApp());

    expect(find.text('Artory'), findsOneWidget);
    expect(find.text('Discover Art,'), findsOneWidget);
    expect(find.text('Collect Stories.'), findsOneWidget);
  });
}