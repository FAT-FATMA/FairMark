import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/data/models/assignment_model.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/screens/student-submission_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultDetailsScreen extends StatelessWidget {
  final StudentAssignmentModel assignment;

  const ResultDetailsScreen({super.key, required this.assignment});

  bool get isPassed =>
      assignment.score != null &&
      (assignment.score! >= assignment.totalMark * 0.5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Result Details"), centerTitle: true),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ================= TOP CARD =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.title,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// SCORE
                      Expanded(
                        child: Text(
                          assignment.score != null
                              ? "${assignment.score}/${assignment.totalMark}"
                              : "Pending...",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: assignment.score == null
                                ? Colors.orange
                                : isPassed
                                ? AppColors.primary
                                : Colors.red,
                          ),
                        ),
                      ),

                      /// STATUS CHIP
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: assignment.score == null
                              ? Colors.orange.withOpacity(0.15)
                              : isPassed
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          assignment.score == null
                              ? "Pending"
                              : isPassed
                              ? "Passed"
                              : "Failed",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: assignment.score == null
                                ? Colors.orange
                                : isPassed
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (assignment.score != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      "Total Mark: ${assignment.totalMark}",
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSubtitle,
                      ),
                    ),
                  ],

                  if (assignment.similarity != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: (assignment.similarity ?? 0) > 60
                              ? Colors.red
                              : Colors.orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Similarity: ${assignment.similarity}%",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: (assignment.similarity ?? 0) > 60
                                ? Colors.red
                                : Colors.orange,
                          ),
                        ),
                        if ((assignment.similarity ?? 0) > 60)
                          const Text(
                            " - Score set to 0",
                            style: TextStyle(fontSize: 12, color: Colors.red),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ================= STATUS CARD =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Submission Info",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  _infoRow(
                    "Status",
                    assignment.status == "ai_graded"
                        ? "AI Graded ✅"
                        : assignment.status == "submitted"
                        ? "Under Review ⏳"
                        : assignment.status,
                  ),

                  const SizedBox(height: 8),

                  _infoRow(
                    "Due Date",
                    "${assignment.dueDate.day}/${assignment.dueDate.month}/${assignment.dueDate.year}",
                  ),

                  if (assignment.score != null) ...[
                    const SizedBox(height: 8),
                    _infoRow(
                      "Score",
                      "${assignment.score} / ${assignment.totalMark}",
                      valueColor: isPassed ? Colors.green : Colors.red,
                    ),
                  ],

                  if (assignment.similarity != null) ...[
                    const SizedBox(height: 8),
                    _infoRow(
                      "AI Similarity",
                      "${assignment.similarity}%",
                      valueColor: (assignment.similarity ?? 0) > 60
                          ? Colors.red
                          : Colors.green,
                    ),
                  ],

                  const SizedBox(height: 20),

                  if (assignment.score == null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Your submission is being processed by AI. Results will appear soon.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 24),

                
                  // const SizedBox(height: 24),
                  if (assignment.submissionId != null &&
                      assignment.score != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<StudentCubit>(),
                                child: StudentSubmissionReviewScreen(
                                  submissionId: assignment.submissionId!,
                                  assignmentTitle: assignment.title,
                                ),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.rate_review_outlined),
                        label: const Text("View Submission Review"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSubtitle),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
