
import 'package:fairmark/core/constants/colors.dart';
import 'package:flutter/material.dart';

class StudentHomeTaskCard extends StatelessWidget {
  final String title;
  final String dueDate;
  final String status;
  final int? score;
  final int? totalMark;
  final VoidCallback? onSubmit;
  final VoidCallback? onViewResult;

  const StudentHomeTaskCard({
    super.key,
    required this.title,
    required this.dueDate,
    required this.status,
    this.score,
    this.totalMark,
    this.onSubmit,
    this.onViewResult,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title + Due Date
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Due: $dueDate",
            style: const TextStyle(fontSize: 13, color: AppColors.textSubtitle),
          ),
          const SizedBox(height: 14),

          /// Bottom Section
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    switch (status) {
      case "not_submitted":
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Chip(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              label: const Text(
                "Not Submitted",
                style: TextStyle(color: AppColors.textSubtitle, fontSize: 12),
              ),
              backgroundColor: AppColors.background,
              side: const BorderSide(color: AppColors.textSubtitle),
            ),
            SizedBox(
              height: 42,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                onPressed: onSubmit,
                child: const Text(
                  "Submit Answer",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );

      case "submitted":
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hourglass_top, size: 16, color: Colors.orange),
              SizedBox(width: 6),
              Text(
                "Pending Grading",
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );

      case "ai_graded":
        if (score != null) {
          return _gradedSection();
        }
        return _pendingSection();

      case "graded":
        return _gradedSection();

      default:
        return _pendingSection();
    }
  }

  Widget _pendingSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_top, size: 16, color: Colors.orange),
          SizedBox(width: 6),
          Text(
            "Pending Grading",
            style: TextStyle(
              color: Colors.orange,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradedSection() {
    final isPassed = (score ?? 0) >= ((totalMark ?? 100) * 0.5);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$score / ${totalMark ?? '?'}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isPassed ? AppColors.primary : Colors.red,
              ),
            ),
            Text(
              isPassed ? "Passed ✅" : "Failed ❌",
              style: TextStyle(
                fontSize: 12,
                color: isPassed ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 42,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22),
            ),
            onPressed: onViewResult,
            child: const Text(
              "View Result",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
