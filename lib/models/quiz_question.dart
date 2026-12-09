import 'artwork.dart';

enum QuizQuestionType {
  guessArtist,
  guessTitle,
}

class QuizQuestion {
  final Artwork artwork;
  final QuizQuestionType type;
  final List<String> options;

  const QuizQuestion({
    required this.artwork,
    required this.type,
    required this.options,
  });

  String get questionText {
    switch (type) {
      case QuizQuestionType.guessArtist:
        return 'Who created this artwork?';
      case QuizQuestionType.guessTitle:
        return 'What is the title of this artwork?';
    }
  }

  String get correctAnswer {
    switch (type) {
      case QuizQuestionType.guessArtist:
        return artwork.artist;
      case QuizQuestionType.guessTitle:
        return artwork.title;
    }
  }
}