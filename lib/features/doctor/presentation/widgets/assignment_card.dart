import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:flutter/material.dart';

class AssignmentCard extends StatelessWidget {
  final AssignmentModel assignment;
  final VoidCallback? onPressed;

  const AssignmentCard({super.key, required this.assignment, this.onPressed});

  @override
  Widget build(BuildContext context) {
    // final double progress = assignment.submitted / assignment.totalStudents;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(blurRadius: 6, color: Colors.black.withOpacity(.05)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 Title + Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  assignment.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _StatusBadge(status: assignment.status),
            ],
          ),

          const SizedBox(height: 6),

          /// 🔹 Subject
          Text(
            "Total Mark: ${assignment.totalMark}",
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSubtitle),
          ),
          const SizedBox(height: 10),

          /// 🔹 Submission Text
          Text(
            // "${assignment.submitted}/${assignment.totalStudents} submitted",
            "${assignment.attemptedCount} submitted",
            style: Theme.of(context).textTheme.bodySmall,
          ),

          const SizedBox(height: 8),

          /// 📊 Progress Bar
          // ClipRRect(
          //   borderRadius: BorderRadius.circular(6),
          //   child: LinearProgressIndicator(
          //     value: progress,
          //     minHeight: 6,
          //     backgroundColor: Colors.grey.shade200,
          //     valueColor: AlwaysStoppedAnimation(AppColors.primary),
          //   ),
          // ),
          const SizedBox(height: 14),

          ///  Animated Button
          Align(
            alignment: Alignment.centerRight,
            child: _AnimatedButton(onPressed: onPressed),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final bool isOpen = status == "open";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOpen ? Colors.green.shade100 : Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isOpen ? Colors.green.shade700 : Colors.red.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _AnimatedButton extends StatefulWidget {
  final VoidCallback? onPressed;

  const _AnimatedButton({this.onPressed});

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            "View Results",
            style: TextStyle(
              color: AppColors.background,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
