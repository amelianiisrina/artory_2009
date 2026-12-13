import 'package:flutter/material.dart';

import '../models/quiz_question.dart';
import '../services/quiz_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

import 'quiz_result_page.dart';

class QuizGamePage extends StatefulWidget {
  const QuizGamePage({super.key});

  @override
  State<QuizGamePage> createState() => _QuizGamePageState();
}

class _QuizGamePageState extends State<QuizGamePage> {
  // Service untuk membuat kumpulan pertanyaan kuis.
  final QuizService _quizService = QuizService();

  // Menyimpan seluruh pertanyaan yang berhasil dibuat.
  List<QuizQuestion> _questions = [];

  // Menyimpan jawaban pengguna.
  // Key = indeks pertanyaan, Value = jawaban yang dipilih.
  final Map<int, String> _answers = {};

  // Indeks pertanyaan yang sedang ditampilkan.
  int _currentQuestionIndex = 0;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // Memuat pertanyaan ketika halaman pertama kali dibuat.
    _loadQuestions();
  }

  // Mengambil dan menyiapkan pertanyaan dari QuizService.
  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final questions = await _quizService.generateQuestions(
        questionCount: 10,
      );

      // Memastikan widget masih aktif sebelum memanggil setState.
      if (!mounted) return;

      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      // Menyimpan pesan error untuk ditampilkan kepada pengguna.
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Menyimpan jawaban pengguna untuk pertanyaan yang sedang dibuka.
  void _selectAnswer(String answer) {
    setState(() {
      _answers[_currentQuestionIndex] = answer;
    });
  }

  // Berpindah ke pertanyaan berikutnya.
  // Jika sudah berada di pertanyaan terakhir, kuis akan diselesaikan.
  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _finishQuiz();
    }
  }

  // Kembali ke pertanyaan sebelumnya.
  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  // Mengirim data pertanyaan dan jawaban ke halaman hasil.
  void _finishQuiz() {
    // pushReplacement mengganti halaman kuis dengan halaman hasil.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultPage(
          questions: _questions,
          answers: _answers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Tampilan ketika pertanyaan masih dimuat.
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Guess the Artwork')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Tampilan jika terjadi kesalahan saat memuat pertanyaan.
    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Guess the Artwork')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_outlined,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  // Memanggil kembali proses pemuatan pertanyaan.
                  onPressed: _loadQuestions,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Menangani kondisi ketika tidak ada pertanyaan yang tersedia.
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('No questions available.'),
        ),
      );
    }

    // Mengambil data pertanyaan berdasarkan indeks yang sedang aktif.
    final question = _questions[_currentQuestionIndex];

    // Mengambil jawaban yang sebelumnya dipilih untuk pertanyaan ini.
    final selectedAnswer = _answers[_currentQuestionIndex];

    // Menghitung progres kuis dalam bentuk nilai 0 sampai 1.
    final progress = (_currentQuestionIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Guess the Artwork',
          style: AppTextStyles.sectionHeading.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Menampilkan nomor pertanyaan dan progres kuis.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'QUESTION ${_currentQuestionIndex + 1}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.berry,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        '${_currentQuestionIndex + 1} / ${_questions.length}',
                        style: AppTextStyles.caption.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.deepPlum,
                    ),
                  ),
                ],
              ),
            ),

            // Menampilkan gambar artwork dan teks pertanyaan.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Image.network(
                          question.artwork.imageUrl,
                          headers: {
                            'AIC-User-Agent':
                                'Artory (contact: amelianiisrina@gmail.com)',
                          },
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            // Menampilkan indikator selama gambar dimuat.
                            if (progress == null) return child;

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // Menampilkan ikon pengganti jika gambar gagal dimuat.
                            return Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 48,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Teks pertanyaan diperoleh dari getter questionText.
                    Text(
                      question.questionText,
                      style: AppTextStyles.pageHeading.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Choose the correct answer below.',
                      style: AppTextStyles.body.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Membuat widget pilihan jawaban dari setiap elemen options.
                    ...question.options.map((option) {
                      // Memeriksa apakah pilihan ini sudah dipilih pengguna.
                      final isSelected = selectedAnswer == option;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          // Menyimpan pilihan pengguna ketika ditekan.
                          onTap: () => _selectAnswer(option),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              // Tampilan berbeda untuk pilihan yang sedang dipilih.
                              color: isSelected
                                  ? AppColors.lavender.withValues(alpha: 0.35)
                                  : theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.deepPlum
                                    : theme.colorScheme.outlineVariant,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option,
                                    style: AppTextStyles.body.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                // Ikon centang hanya muncul pada pilihan aktif.
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.deepPlum,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Tombol navigasi untuk berpindah antarpertanyaan.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Row(
                children: [
                  // Tombol Previous hanya muncul jika bukan pertanyaan pertama.
                  if (_currentQuestionIndex > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousQuestion,
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      // Tombol tidak aktif jika pengguna belum memilih jawaban.
                      onPressed:
                          selectedAnswer == null ? null : _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepPlum,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      // Tombol berubah menjadi Finish pada pertanyaan terakhir.
                      child: Text(
                        _currentQuestionIndex == _questions.length - 1
                            ? 'Finish'
                            : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}