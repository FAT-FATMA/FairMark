import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:fairmark/core/constants/colors.dart';

class StudentUploadBox extends StatelessWidget {
  final VoidCallback onTap;

  const StudentUploadBox({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        options: const RoundedRectDottedBorderOptions(
          color: Color(0xFF225DBD),
          strokeWidth: 1.5,
          dashPattern: [6, 4],
          radius: Radius.circular(16),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 35),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.primary.withOpacity(.05),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.upload_rounded, size: 40, color: AppColors.primary),
              SizedBox(height: 12),
              Text(
                "Tap to upload your answers",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Images or PDF",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
