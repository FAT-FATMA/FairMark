import 'package:flutter/material.dart';

class SortChip extends StatelessWidget {
  final String label;

  const SortChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: const Color(0xFFE8F0FE),
      labelStyle: const TextStyle(
        color: Color(0xFF225DBD),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
