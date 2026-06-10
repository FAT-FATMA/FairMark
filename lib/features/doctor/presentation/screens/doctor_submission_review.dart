// submission_review_screen.dart

import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/submission_review_model.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubmissionReviewScreen extends StatefulWidget {
  final String submissionId;
  final String studentName;
  final String assignmentTitle;

  const SubmissionReviewScreen({
    super.key,
    required this.submissionId,
    required this.studentName,
    required this.assignmentTitle,
  });

  @override
  State<SubmissionReviewScreen> createState() => _SubmissionReviewScreenState();
}

class _SubmissionReviewScreenState extends State<SubmissionReviewScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().loadSubmissionReview(widget.submissionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submission Review"), centerTitle: true),
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }
          if (state is DoctorReviewLoaded) {
            return _buildReview(state.review);
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildReview(SubmissionReviewModel review) {
    final items = review.items;
    final current = items[_currentIndex];
    final total = items.length;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ── Student Info Card ──
                _buildInfoCard(review),

                const SizedBox(height: 16),

                // ── Question Card ──
                _buildSectionCard(
                  title: "Question",
                  child: Text(
                    current.question,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Student Answer Card ──
                _buildSectionCard(
                  title: "Student Answer",
                  trailing: current.answerStatus == 'not_attempted'
                      ? _badge("Not Attempted", Colors.grey)
                      : current.isCorrect
                      ? _badge("Correct", Colors.green)
                      : _badge("Incorrect", Colors.red),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        current.studentAnswer.isEmpty
                            ? "— No answer —"
                            : current.studentAnswer,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (current.correctAnswer.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          "Correct Answer: ${current.correctAnswer}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Feedback / AI Detection ──
                if (current.feedback.isNotEmpty &&
                    !current.feedback.startsWith("Grading error") &&
                    !current.feedback.startsWith("Question not attempted"))
                  _buildFeedbackCard(current),

                // ── AI Detection Warning ──
                if (current.aiDetection != null &&
                    current.aiDetection!.aiPercentage > 20)
                  _buildAiWarningCard(current.aiDetection!),

                // ── Grading Error Note ──
                if (current.feedback.startsWith("Grading error"))
                  _buildNoteCard(
                    text:
                        "⚠️ This question couldn't be graded automatically (API limit). Manual review needed.",

                    color: Colors.orange.shade50,
                    borderColor: Colors.orange,
                    textColor: Colors.orange.shade800,
                  ),
              ],
            ),
          ),
        ),

        // ── Navigation ──
        _buildNavigation(total),
      ],
    );
  }

  Widget _buildInfoCard(SubmissionReviewModel review) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.student.name.isNotEmpty
                ? review.student.name
                : review.student.email,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "ID: ${review.student.id}",
            style: const TextStyle(fontSize: 12, color: AppColors.textSubtitle),
          ),
          Text(
            "Assignment: ${review.assignmentTitle}",
            style: const TextStyle(fontSize: 12, color: AppColors.textSubtitle),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(
                "AI Score: ${review.score.toStringAsFixed(1)}",
                AppColors.primary,
              ),
              const SizedBox(width: 8),
              _infoChip(
                "Status: ${review.status.replaceAll('_', ' ')}",
                review.status == 'graded' ? Colors.green : Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSubtitle,
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(ReviewItem item) {
    final hasSimilarity = item.similarity != null && item.similarity! > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: hasSimilarity ? Colors.orange.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasSimilarity ? Colors.orange : Colors.green,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasSimilarity) ...[
            Text(
              "Similarity Detected",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Some parts of your answer show similarity to existing sources.\nPlease ensure your work is original.",
              style: TextStyle(color: Colors.orange.shade700, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              "Similarity: ${item.similarity!.toStringAsFixed(0)}%",
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            "Score for this question: ${item.score.toStringAsFixed(1)} / ${item.maxScore.toStringAsFixed(0)}",
            style: TextStyle(
              color: hasSimilarity
                  ? Colors.orange.shade800
                  : Colors.green.shade800,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          if (item.feedback.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.feedback,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAiWarningCard(AiDetection ai) {
    return _buildNoteCard(
      text:
          "🤖 AI Detection: ${ai.aiPercentage.toStringAsFixed(0)}% AI-generated content detected.\nDecision: ${ai.decision}",
      color: Colors.red.shade50,
      borderColor: Colors.red,
      textColor: Colors.red.shade800,
    );
  }

  Widget _buildNoteCard({
    required String text,
    required Color color,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(text, style: TextStyle(fontSize: 13, color: textColor)),
    );
  }

  Widget _buildNavigation(int total) {
    final current = context.read<DoctorCubit>().state;
    ReviewItem? item;
    if (current is DoctorReviewLoaded) {
      item = current.review.items[_currentIndex];
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous
          OutlinedButton.icon(
            onPressed: _currentIndex > 0
                ? () => setState(() => _currentIndex--)
                : null,
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text("Previous"),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Counter
          Text(
            "Question ${_currentIndex + 1} of $total",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          // Next
          ElevatedButton.icon(
            onPressed: _currentIndex < total - 1
                ? () => setState(() => _currentIndex++)
                : null,
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text("Next"),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
