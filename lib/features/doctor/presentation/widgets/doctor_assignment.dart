import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:flutter/material.dart';

class DoctorAssignmentCard extends StatelessWidget {
  final AssignmentModel assignment;
  final VoidCallback onTap;

  const DoctorAssignmentCard({
    super.key,
    required this.assignment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
          /// Title
          Text(
            assignment.title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 4),

          /// Course
          Text(
            assignment.title,
            style: const TextStyle(fontSize: 12, color: AppColors.textSubtitle),
          ),

          const SizedBox(height: 6),

          /// Due Date
          Text(
            "Due: ${assignment.dueDate}",
            style: const TextStyle(fontSize: 12, color: AppColors.textSubtitle),
          ),

          const SizedBox(height: 6),

          /// Submitted Count
          Text(
            "${assignment.attemptedCount} submitted",
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onTap,
              child: const Text(
                "View Submissions",
                style: TextStyle(color: AppColors.background),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
