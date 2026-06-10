import 'package:flutter/material.dart';
import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/data/models/assignment_model.dart';

class StudentResultCard extends StatelessWidget {
  final StudentAssignmentModel assignment;
  final VoidCallback onTap;

  const StudentResultCard({
    super.key,
    required this.assignment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    
    final isPassed = (assignment.score ?? 0) >= (assignment.totalMark * 0.5);

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            /// Title
            Text(
              assignment.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),

            const SizedBox(height: 10),

            /// Score + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                /// Percentage
                Text(
                  // "${assignment.score ?? 0}%",
                  assignment.score != null
                      ? "${assignment.score}/${assignment.totalMark}"
                      : "Pending...",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isPassed ? AppColors.primary : Colors.red,
                  ),
                ),

                /// Status Chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isPassed
                        ? Colors.blue.withOpacity(.15)
                        : Colors.red.withOpacity(.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    assignment.score == null
                        ? "Pending"
                        : isPassed
                        ? "Passed"
                        : "Failed",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isPassed ? Colors.blue : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
