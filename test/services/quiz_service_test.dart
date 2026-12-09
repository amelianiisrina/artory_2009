import 'package:flutter_test/flutter_test.dart';

import 'package:artory_2009/models/artwork.dart';
import 'package:artory_2009/models/quiz_question.dart';
import 'package:artory_2009/services/art_institute_service.dart';
import 'package:artory_2009/services/quiz_service.dart';

class FakeArtInstituteService extends ArtInstituteService {
  final List<Artwork> fakeArtworks;

  FakeArtInstituteService(this.fakeArtworks);

  @override
  Future<List<Artwork>> fetchArtworks({
    int limit = 20,
    int page = 1,
  }) async {
    return fakeArtworks;
  }
}

List<Artwork> createTestArtworks(int count) {
  return List.generate(
    count,
    (index) => Artwork(
      id: index + 1,
      title: 'Artwork $index',
      artist: 'Artist $index',
      date: '1900',
      medium: 'Oil on canvas',
      imageId: 'image_$index',
      description: 'Test artwork $index',
    ),
  );
}

void main() {
  late List<Artwork> artworks;
  late QuizService quizService;

  setUp(() {
    artworks = createTestArtworks(20);

    quizService = QuizService(
      artInstituteService: FakeArtInstituteService(artworks),
    );
  });

  test('should generate 10 questions', () async {
    final questions = await quizService.generateQuestions();

    expect(questions.length, 10);
  });

  test('should alternate between artist and title questions',
      () async {
    final questions = await quizService.generateQuestions();

    for (int i = 0; i < questions.length; i++) {
      final expectedType = i.isEven
          ? QuizQuestionType.guessArtist
          : QuizQuestionType.guessTitle;

      expect(questions[i].type, expectedType);
    }
  });

  test('should provide four unique answer options', () async {
    final questions = await quizService.generateQuestions();

    for (final question in questions) {
      expect(question.options.length, 4);
      expect(question.options.toSet().length, 4);
    }
  });

  test('should include the correct answer in options',
      () async {
    final questions = await quizService.generateQuestions();

    for (final question in questions) {
      expect(
        question.options,
        contains(question.correctAnswer),
      );
    }
  });

  test('should not repeat the same artwork', () async {
    final questions = await quizService.generateQuestions();

    final artworkIds = questions
        .map((question) => question.artwork.id)
        .toSet();

    expect(artworkIds.length, questions.length);
  });

  test('should throw exception when artworks are insufficient',
      () async {
    final service = QuizService(
      artInstituteService: FakeArtInstituteService(
        createTestArtworks(5),
      ),
    );

    expect(
      service.generateQuestions(),
      throwsException,
    );
  });
}