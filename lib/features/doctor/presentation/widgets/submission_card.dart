import 'package:flutter/material.dart';
import 'package:fairmark/core/constants/colors.dart';
import '../../data/models/submission_model.dart';

class SubmissionCard extends StatelessWidget {
  final SubmissionModel submission;
  final VoidCallback? onView;
  final VoidCallback? onReview;

  const SubmissionCard({
    super.key,
    required this.submission,
    this.onView,
    this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final isGraded = submission.status == "graded";
    final isNotSubmitted = submission.status == "not_submitted";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ///  Name + ID
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                child: Icon(Icons.person, size: 18),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                 
                  Text(
                    submission.studentEmail,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                 
                  Text(
                    "ID: ${submission.studentId}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSubtitle,
                    ),
                  ),
                  Text(
                    "Score: ${submission.score?.toInt() ?? 0}",
                    style: const TextStyle(color: AppColors.primary),
                  ),
                  Text(
                    "Status: ${submission.status}",
                    style: const TextStyle(color: AppColors.textSubtitle),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// Status
          if (isNotSubmitted)
            const Text(
              "Status: Not Submitted",
              style: TextStyle(color: AppColors.failedNumber),
            ),

          if (!isNotSubmitted) ...[
            Text("Status: ${isGraded ? "AI Graded" : "Reviewed"}"),
            Text(
              "Score: ${submission.score?.toInt() ?? 0} / ${submission.score?.toInt() ?? 0}",
            ),
            Text(
              "Similarity: ${submission.similarity ?? 0}%",
              style: TextStyle(
                color: (submission.similarity ?? 0) > 50
                    ? AppColors.failedNumber
                    : AppColors.primary,
              ),
            ),
          ],

          const SizedBox(height: 12),

          /// Buttons
          if (!isNotSubmitted)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: onView,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text(
                    "View Submission",
                    style: TextStyle(color: AppColors.background),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
        ],
      ),
    );
  }
}
