
import 'package:flutter/material.dart';
import 'package:fairmark/core/constants/colors.dart';

class StudentTaskCard extends StatelessWidget {
  final String title;
  final String? dueDate;
  final String status;
  final int? score;
  final int? totalMark;
  final int? similarity;
  final VoidCallback? onSubmit;
  final VoidCallback? onViewResult;

  const StudentTaskCard({
    super.key,
    required this.title,
    this.dueDate,
    required this.status,
    this.score,
    this.totalMark,
    this.similarity,
    this.onSubmit,
    this.onViewResult,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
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
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (dueDate != null)
            Text(
              "Due: $dueDate",
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          const SizedBox(height: 12),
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
                style: TextStyle(color: AppColors.textSubtitle),
              ),
              backgroundColor: AppColors.background,
              side: const BorderSide(color: AppColors.textSubtitle),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onSubmit,
              child: const Text(
                "Submit Answer",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );

      case "submitted":
        return _pendingSection();

      case "ai_graded":
        if (score != null) return _gradedSection();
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
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: onViewResult,
          child: const Text(
            "View Result",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
