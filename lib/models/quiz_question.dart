import 'artwork.dart';

// Enum untuk menentukan jenis pertanyaan dalam kuis.
enum QuizQuestionType {
  guessArtist,
  guessTitle,
}

class QuizQuestion {
  // Artwork yang menjadi objek pertanyaan.
  final Artwork artwork;

  // Jenis pertanyaan: menebak artist atau judul artwork.
  final QuizQuestionType type;

  // Empat pilihan jawaban yang ditampilkan kepada pengguna.
  final List<String> options;

  // Constructor untuk membuat objek QuizQuestion.
  const QuizQuestion({
    required this.artwork,
    required this.type,
    required this.options,
  });

  // Getter untuk menentukan teks pertanyaan berdasarkan jenisnya.
  String get questionText {
    switch (type) {
      case QuizQuestionType.guessArtist:
        return 'Who created this artwork?';
      case QuizQuestionType.guessTitle:
        return 'What is the title of this artwork?';
    }
  }

  // Getter untuk mendapatkan jawaban benar dari data artwork.
  String get correctAnswer {
    switch (type) {
      case QuizQuestionType.guessArtist:
        return artwork.artist;
      case QuizQuestionType.guessTitle:
        return artwork.title;
    }
  }
}