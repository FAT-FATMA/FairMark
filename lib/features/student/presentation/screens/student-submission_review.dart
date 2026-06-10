import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/data/models/submission_model.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/cubit/student_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentSubmissionReviewScreen extends StatefulWidget {
  final String submissionId;
  final String assignmentTitle;

  const StudentSubmissionReviewScreen({
    super.key,
    required this.submissionId,
    required this.assignmentTitle,
  });

  @override
  State<StudentSubmissionReviewScreen> createState() =>
      _StudentSubmissionReviewScreenState();
}

class _StudentSubmissionReviewScreenState
    extends State<StudentSubmissionReviewScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<StudentCubit>().loadSubmissionReview(widget.submissionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submission Review"), centerTitle: true),
      body: BlocBuilder<StudentCubit, StudentState>(
        builder: (context, state) {
          if (state is StudentLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is StudentError) {
            return Center(child: Text(state.message));
          }
          if (state is StudentReviewLoaded) {
            return _buildReview(state.review);
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildReview(StudentSubmissionReviewModel review) {
    final items = review.items;
    if (items.isEmpty) {
      return const Center(child: Text("No review items available."));
    }
    final current = items[_currentIndex];
    final total = items.length;
    final isLast = _currentIndex == total - 1;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ── Question Card ──
                _buildCard(
                  label: "Question",
                  child: Text(
                    current.question,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Your Answer Card ──
                _buildCard(
                  label: "Your Answer",
                  child: Text(
                    current.studentAnswer.isEmpty
                        ? "— Not answered —"
                        : current.studentAnswer,
                    style: TextStyle(
                      fontSize: 14,
                      color: current.studentAnswer.isEmpty
                          ? Colors.grey
                          : AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Feedback / Similarity Card ──
                if (current.answerStatus != 'not_attempted') ...[
                  _buildFeedbackCard(current),
                ],

                // ── AI Detection ──
                if (current.aiDetection != null &&
                    current.aiDetection!.aiPercentage > 20)
                  _buildAiWarningCard(current.aiDetection!),

                // ── Grading Error ──
                if (current.feedback.startsWith("Grading error"))
                  _buildNoteCard(
                    icon: Icons.warning_amber_rounded,
                    text:
                        "This question couldn't be graded automatically. Awaiting manual review.",
                    bgColor: Colors.orange.shade50,
                    borderColor: Colors.orange.shade200,
                    textColor: Colors.orange.shade800,
                  ),

                // ── Manual Review ──
                if (current.needsManualReview &&
                    !current.feedback.startsWith("Grading error"))
                  _buildNoteCard(
                    icon: Icons.edit_note,
                    text:
                        "This answer requires manual review by your instructor.",
                    bgColor: Colors.blue.shade50,
                    borderColor: Colors.blue.shade200,
                    textColor: Colors.blue.shade800,
                  ),
              ],
            ),
          ),
        ),

        // ── Navigation ──
        _buildNavigation(total, isLast),
      ],
    );
  }

  Widget _buildCard({required String label, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSubtitle,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(ReviewItem item) {
    final hasSimilarity = item.similarity != null && item.similarity! > 0;
    final isGradingError = item.feedback.startsWith("Grading error");

    // لو grading error مش هنعرض الكارت ده
    if (isGradingError) return const SizedBox();

    final bgColor = hasSimilarity
        ? Colors.orange.shade50
        : Colors.green.shade50;
    final borderColor = hasSimilarity ? Colors.orange : Colors.green;
    final textColor = hasSimilarity
        ? Colors.orange.shade800
        : Colors.green.shade800;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasSimilarity) ...[
            Text(
              "Similarity Detected",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Some parts of your answer show similarity to existing sources.\nPlease ensure your work is original.",
              style: TextStyle(color: textColor, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 6),
            Text(
              "Similarity: ${item.similarity!.toStringAsFixed(0)}%",
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
          ],

          Text(
            "Score for this question: ${item.score.toStringAsFixed(1)} / ${item.maxScore.toStringAsFixed(0)}",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),

          if (item.feedback.isNotEmpty && !hasSimilarity) ...[
            const SizedBox(height: 8),
            Text(
              item.feedback,
              style: TextStyle(fontSize: 13, color: textColor, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAiWarningCard(AiDetection ai) {
    return _buildNoteCard(
      icon: Icons.smart_toy_outlined,
      text:
          "AI content detected: ${ai.aiPercentage.toStringAsFixed(0)}% of your answer appears AI-generated.",
      bgColor: Colors.red.shade50,
      borderColor: Colors.red.shade200,
      textColor: Colors.red.shade800,
    );
  }

  Widget _buildNoteCard({
    required IconData icon,
    required String text,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: textColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation(int total, bool isLast) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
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
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),

          // Next / Done
          ElevatedButton.icon(
            onPressed: () {
              if (isLast) {
                Navigator.pop(context);
              } else {
                setState(() => _currentIndex++);
              }
            },
            icon: Icon(isLast ? Icons.check : Icons.arrow_forward, size: 16),
            label: Text(isLast ? "Done" : "Next"),
            style: ElevatedButton.styleFrom(
              backgroundColor: isLast ? Colors.green : AppColors.primary,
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
}
