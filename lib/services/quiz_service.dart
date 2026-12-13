import 'dart:math';

import '../models/quiz_question.dart';
import 'art_institute_service.dart';

class QuizService {
  final ArtInstituteService _artInstituteService;
  final Random _random;

  // Dependency injection: service dan Random bisa diganti,
  // misalnya menggunakan objek palsu saat pengujian.
  QuizService({
    ArtInstituteService? artInstituteService,
    Random? random,
  })  : _artInstituteService =
            artInstituteService ?? ArtInstituteService(),
        _random = random ?? Random();

  Future<List<QuizQuestion>> generateQuestions({
    int questionCount = 10,
  }) async {
    // Mengambil maksimal 100 artwork dari API.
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
    // ID digunakan sebagai key agar setiap artwork bersifat unik.
    final uniqueArtworks = {
      for (final artwork in validArtworks) artwork.id: artwork,
    }.values.toList();

    // Memastikan jumlah artwork cukup untuk membuat soal.
    if (uniqueArtworks.length < questionCount) {
      throw Exception(
        'Not enough artworks available to start the quiz.',
      );
    }

    // Mengacak urutan artwork menggunakan Random.
    uniqueArtworks.shuffle(_random);

    // Memilih sejumlah artwork sesuai jumlah soal yang diminta.
    final selectedArtworks = uniqueArtworks
        .take(questionCount)
        .toList();

    final questions = <QuizQuestion>[];

    // Membuat satu pertanyaan untuk setiap artwork terpilih.
    for (int i = 0; i < selectedArtworks.length; i++) {
      final artwork = selectedArtworks[i];

      // Pertanyaan bergantian antara artist dan title.
      final type = i.isEven
          ? QuizQuestionType.guessArtist
          : QuizQuestionType.guessTitle;

      // Menentukan jawaban benar berdasarkan jenis pertanyaan.
      final correctAnswer = type == QuizQuestionType.guessArtist
          ? artwork.artist
          : artwork.title;

      // Mengambil kandidat jawaban salah dari artwork lain.
      final distractors = uniqueArtworks
          .where((item) => item.id != artwork.id)
          .map((item) {
            return type == QuizQuestionType.guessArtist
                ? item.artist
                : item.title;
          })
          .where((answer) {
            // Menghindari jawaban kosong atau sama dengan jawaban benar.
            return answer.trim().isNotEmpty &&
                answer.toLowerCase() !=
                    correctAnswer.toLowerCase();
          })
          // Menghapus jawaban yang duplikat.
          .toSet()
          .toList();

      // Setiap soal membutuhkan minimal tiga jawaban salah.
      if (distractors.length < 3) {
        throw Exception(
          'Not enough answer options available.',
        );
      }

      // Mengacak kandidat jawaban salah.
      distractors.shuffle(_random);

      // Menggabungkan satu jawaban benar dengan tiga jawaban salah.
      // Spread operator (...) memasukkan isi list distractors.
      // Seluruh pilihan kemudian diacak kembali.
      final options = [
        correctAnswer,
        ...distractors.take(3),
      ]..shuffle(_random);

      // Menyimpan soal yang sudah dibuat ke dalam list.
      questions.add(
        QuizQuestion(
          artwork: artwork,
          type: type,
          options: options,
        ),
      );
    }

    // Mengembalikan seluruh soal yang berhasil dibuat.
    return questions;
  }
}