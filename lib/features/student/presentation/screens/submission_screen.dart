
import 'dart:io';

import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/presentation/widgets/upload_box.dart';
import 'package:fairmark/features/student/data/models/assignment_model.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class StudentSubmissionScreen extends StatefulWidget {
  final StudentAssignmentModel assignment;

  const StudentSubmissionScreen({super.key, required this.assignment});

  @override
  State<StudentSubmissionScreen> createState() =>
      _StudentSubmissionScreenState();
}

class _StudentSubmissionScreenState extends State<StudentSubmissionScreen> {
  List<File> selectedFiles = []; // ← بدل File? selectedFile
  final answerController = TextEditingController(); // ← ضيفي دي
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  /// ================= PICK IMAGE / PDF =================

 
  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Take Photo"),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await _picker.pickImage(
                  source: ImageSource.camera,
                );
                if (image != null) {
                  setState(() => selectedFiles.add(File(image.path)));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Pick from Gallery"),
              onTap: () async {
                Navigator.pop(context);
                final List<XFile> images = await _picker.pickMultiImage();
                if (images.isNotEmpty) {
                  setState(() {
                    selectedFiles.addAll(images.map((e) => File(e.path)));
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text("Upload PDF"),
              onTap: () async {
                Navigator.pop(context);
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf'],
                );
                if (result != null && result.files.single.path != null) {
                  setState(
                    () => selectedFiles.add(File(result.files.single.path!)),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() async {
    print("SUBMIT PRESSED");
    print("Files: ${selectedFiles.length}");
    print("Text: ${answerController.text}");
    if (selectedFiles.isEmpty && answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please upload a file or write your answer"),
        ),
      );
      return;
    }

    await context.read<StudentCubit>().submitAssignment(
      assignmentId: widget.assignment.id,
      answerText: answerController.text.trim().isEmpty
          ? null
          : answerController.text.trim(),
      answerFiles: selectedFiles.isNotEmpty ? selectedFiles : null,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 60, color: AppColors.primary),
              SizedBox(height: 16),
              Text(
                "Answer Submitted Successfully 🎉",
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context);
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final assignment = widget.assignment;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,

        title: Text(
          assignment.title,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              assignment.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Due: ${assignment.dueDate.day}/${assignment.dueDate.month}/${assignment.dueDate.year}",
              style: const TextStyle(color: AppColors.textSubtitle),
            ),
            const SizedBox(height: 30),
            UploadBox(onTap: _showPickerOptions),
            const SizedBox(height: 12),

            if (selectedFiles.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: selectedFiles.length,
                itemBuilder: (context, index) {
                  final file = selectedFiles[index];

                  final isImage =
                      file.path.endsWith('.jpg') ||
                      file.path.endsWith('.jpeg') ||
                      file.path.endsWith('.png');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(.07),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isImage ? Icons.image : Icons.picture_as_pdf,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            file.path.split('/').last,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => selectedFiles.removeAt(index)),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Container(height: 1, color: Colors.grey.shade300),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("OR", style: TextStyle(color: Colors.grey)),
                ),
                Expanded(
                  child: Container(height: 1, color: Colors.grey.shade300),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: answerController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: "Write your answer here...",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _submit,
                child: const Text(
                  "Submit Answer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
