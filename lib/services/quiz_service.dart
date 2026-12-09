import 'dart:math';

import '../models/quiz_question.dart';
import 'art_institute_service.dart';

class QuizService {
  final ArtInstituteService _artInstituteService;
  final Random _random;

  QuizService({
    ArtInstituteService? artInstituteService,
    Random? random,
  })  : _artInstituteService =
            artInstituteService ?? ArtInstituteService(),
        _random = random ?? Random();

  Future<List<QuizQuestion>> generateQuestions({
    int questionCount = 10,
  }) async {
    // Mengambil kumpulan artwork dari API.
    final artworks = await _artInstituteService.fetchArtworks(
      limit: 100,
    );

    // Hanya menggunakan artwork dengan data lengkap.
    final validArtworks = artworks.where((artwork) {
      return artwork.imageId.isNotEmpty &&
          artwork.title.trim().isNotEmpty &&
          artwork.title != 'Untitled' &&
          artwork.artist.trim().isNotEmpty &&
          artwork.artist != 'Unknown Artist';
    }).toList();

    // Menghindari artwork yang sama muncul lebih dari sekali.
    final uniqueArtworks = {
      for (final artwork in validArtworks) artwork.id: artwork,
    }.values.toList();

    if (uniqueArtworks.length < questionCount) {
      throw Exception(
        'Not enough artworks available to start the quiz.',
      );
    }

    uniqueArtworks.shuffle(_random);

    final selectedArtworks = uniqueArtworks
        .take(questionCount)
        .toList();

    final questions = <QuizQuestion>[];

    for (int i = 0; i < selectedArtworks.length; i++) {
      final artwork = selectedArtworks[i];

      // Pertanyaan bergantian antara artist dan title.
      final type = i.isEven
          ? QuizQuestionType.guessArtist
          : QuizQuestionType.guessTitle;

      final correctAnswer = type == QuizQuestionType.guessArtist
          ? artwork.artist
          : artwork.title;

      // Mengambil tiga jawaban salah yang berbeda.
      final distractors = uniqueArtworks
          .where((item) => item.id != artwork.id)
          .map((item) {
            return type == QuizQuestionType.guessArtist
                ? item.artist
                : item.title;
          })
          .where((answer) {
            return answer.trim().isNotEmpty &&
                answer.toLowerCase() !=
                    correctAnswer.toLowerCase();
          })
          .toSet()
          .toList();

      if (distractors.length < 3) {
        throw Exception(
          'Not enough answer options available.',
        );
      }

      distractors.shuffle(_random);

      final options = [
        correctAnswer,
        ...distractors.take(3),
      ]..shuffle(_random);

      questions.add(
        QuizQuestion(
          artwork: artwork,
          type: type,
          options: options,
        ),
      );
    }

    return questions;
  }
}