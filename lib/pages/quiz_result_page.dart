import 'package:flutter/material.dart';

import '../models/quiz_question.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class QuizResultPage extends StatelessWidget {
  final List<QuizQuestion> questions;
  final Map<int, String> answers;

  const QuizResultPage({
    super.key,
    required this.questions,
    required this.answers,
  });

  int get correctCount {
    int count = 0;

    for (int i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i].correctAnswer) {
        count++;
      }
    }

    return count;
  }

  int get score => correctCount * 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final incorrectCount = questions.length - correctCount;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Artory Games',
          style: AppTextStyles.sectionHeading.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ARTORY GAMES / RESULTS',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.berry,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Your results.',
                style: AppTextStyles.pageHeading.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'A little more art, a little more knowledge.',
                style: AppTextStyles.body.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              // Score section.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.deepPlum,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR SCORE',
                      style: TextStyle(
                        color: Colors.white70,
                        letterSpacing: 1.8,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 64,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(
                            bottom: 8,
                            left: 8,
                          ),
                          child: Text(
                            '/ 100',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: questions.isEmpty
                            ? 0
                            : correctCount / questions.length,
                        minHeight: 5,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Answer summary.
              Row(
                children: [
                  Text(
                    '$correctCount correct',
                    style: AppTextStyles.body.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '  ·  ',
                    style: AppTextStyles.body.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '$incorrectCount incorrect',
                    style: AppTextStyles.body.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Divider(
                color: theme.colorScheme.outlineVariant,
              ),

              const SizedBox(height: 20),

              Text(
                'A look back',
                style: AppTextStyles.sectionHeading.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 20),

              // Review all questions.
              ...List.generate(questions.length, (index) {
                final question = questions[index];
                final userAnswer = answers[index];
                final isCorrect =
                    userAnswer == question.correctAnswer;

                return _buildReviewItem(
                  index: index,
                  question: question,
                  userAnswer: userAnswer,
                  isCorrect: isCorrect,
                  theme: theme,
                );
              }),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepPlum,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Back to Explore',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewItem({
    required int index,
    required QuizQuestion question,
    required String? userAnswer,
    required bool isCorrect,
    required ThemeData theme,
  }) {
    final statusColor = isCorrect
        ? AppColors.deepPlum
        : theme.colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'QUESTION ${(index + 1).toString().padLeft(2, '0')}',
                style: AppTextStyles.caption.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              Text(
                isCorrect ? 'Correct' : 'Incorrect',
                style: AppTextStyles.caption.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: Image.network(
                    question.artwork.imageUrl,
                    headers: {
                      'AIC-User-Agent':
                          'Artory (contact: amelianiisrina@gmail.com)',
                    },
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.questionText,
                      style: AppTextStyles.body.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      question.artwork.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            'Your answer',
            style: AppTextStyles.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            userAnswer ?? 'Not answered',
            style: AppTextStyles.body.copyWith(
              color: isCorrect
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (!isCorrect) ...[
            const SizedBox(height: 10),

            Text(
              'Correct answer',
              style: AppTextStyles.caption.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              question.correctAnswer,
              style: AppTextStyles.body.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 18),

          Divider(
            color: theme.colorScheme.outlineVariant,
          ),
        ],
      ),
    );
  }
}