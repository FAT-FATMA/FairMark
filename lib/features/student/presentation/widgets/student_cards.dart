import 'package:flutter/material.dart';
import 'package:fairmark/core/constants/colors.dart';

class StudentStatCard extends StatelessWidget {
  final String title;
  final String value;
  // final IconData icon;

  const StudentStatCard({
    super.key,
    required this.title,
    required this.value,
    // required this.icon,
  });

  @override


  Widget build(BuildContext context) {
    return Container(
      //width: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.textSubtitle.withOpacity(.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// 🔹 Icon
          const SizedBox(height: 12),

          /// 🔹 Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          /// 🔹 Value
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
