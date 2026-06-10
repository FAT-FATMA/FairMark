import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/presentation/widgets/status_badge.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';

class ResultCard extends StatelessWidget {
  final String title;
  final String subject;
  final String status;

  const ResultCard({
    super.key,
    required this.title,
    required this.subject,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    bool isGraded = status == "graded";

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
          /// Title + Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StatusBadge(status: status),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            subject,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSubtitle),
          ),

          const SizedBox(height: 16),

          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
             
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.resultRanking,
                  arguments: title, 
                );
              },
              child: const Text(
                "View Details",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
