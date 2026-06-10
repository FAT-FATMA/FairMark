import 'dart:io';

import 'package:flutter/material.dart';

class FilePreviewWidget extends StatelessWidget {
  final File? file;
  final VoidCallback? onRemove;

  const FilePreviewWidget({super.key, required this.file, this.onRemove});

  @override
  Widget build(BuildContext context) {
    if (file == null) return const SizedBox();

    final fileName = file!.path.split('/').last;
    final isPdf = file!.path.toLowerCase().endsWith(".pdf");

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              isPdf
                  ? const Icon(Icons.picture_as_pdf, color: Colors.red)
                  : const Icon(Icons.image, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(child: Text(fileName, overflow: TextOverflow.ellipsis)),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: onRemove,
              ),
            ],
          ),

          if (!isPdf) const SizedBox(height: 12),

          if (!isPdf)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(file!, height: 150, fit: BoxFit.cover),
            ),
        ],
      ),
    );
  }
}
