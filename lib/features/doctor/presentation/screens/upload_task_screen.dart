import 'dart:io';

import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:fairmark/features/doctor/presentation/widgets/file_preview_widget.dart';
import 'package:fairmark/features/doctor/presentation/widgets/upload_box.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class UploadTaskScreen extends StatefulWidget {
  const UploadTaskScreen({super.key});

  @override
  State<UploadTaskScreen> createState() => _UploadTaskScreenState();
}

class _UploadTaskScreenState extends State<UploadTaskScreen> {
  List<File> assignmentFiles = []; // ← بدل File? assignmentFile
  File? modelAnswerFile;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final totalMarkController = TextEditingController();
  final courseController = TextEditingController();

  DateTime? selectedDate;

  final ImagePicker _picker = ImagePicker();

  /// backend name = kind
  String selectedKind = "exam";

  /// =========================
  /// FILE PICKER
  /// =========================
  void _showAssignmentPickerOptions() {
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
                  setState(() => assignmentFiles.add(File(image.path)));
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
                    assignmentFiles.addAll(images.map((e) => File(e.path)));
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
                    () => assignmentFiles.add(File(result.files.single.path!)),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPickerOptions(Function(File) onFileSelected) {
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
                  onFileSelected(File(image.path));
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
                    assignmentFiles.addAll(images.map((e) => File(e.path)));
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
                  onFileSelected(File(result.files.single.path!));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// =========================
  /// SUCCESS DIALOG
  /// =========================
  void _showSuccess() {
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
                "Uploaded Successfully 🎉",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pop();

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.doctorHome,
        (route) => false,
      );
    });
  }

  /// =========================
  /// SAVE TASK
  /// =========================
  Future<void> saveTask() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        totalMarkController.text.trim().isEmpty ||
        courseController.text.trim().isEmpty || 
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );

      return;
    }

    context.read<DoctorCubit>().createAssignment(
      kind: selectedKind,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      totalMark: int.parse(totalMarkController.text),
      dueDate: selectedDate!,
      course: courseController.text.trim(),
      assignmentFiles: assignmentFiles.isNotEmpty
          ? assignmentFiles
          : null, 
      modelAnswerFile: modelAnswerFile,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DoctorCubit, DoctorState>(
      listener: (context, state) {
        if (state is DoctorUploadSuccess) {
          _showSuccess();
        } else if (state is DoctorError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },

      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(centerTitle: true, title: const Text("Upload Task")),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// =========================
                /// KIND
                /// =========================
                const Text(
                  "Task Type",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  value: selectedKind,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),

                  items: const [
                    DropdownMenuItem(value: "exam", child: Text("Exam")),

                    DropdownMenuItem(
                      value: "assignment",
                      child: Text("Assignment"),
                    ),
                  ],

                  onChanged: (value) {
                    setState(() {
                      selectedKind = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),
                

                /// =========================
                /// COURSE
                /// =========================
                TextFormField(
                  controller: courseController,
                  decoration: InputDecoration(
                    labelText: "Course Name",
                    hintText: "e.g. AI, IOT, CS101",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                /// =========================
                /// TITLE
                /// =========================
                TextFormField(
                  controller: titleController,

                  decoration: InputDecoration(
                    labelText: "Title",

                    filled: true,
                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// =========================
                /// DESCRIPTION
                /// =========================
                TextFormField(
                  controller: descriptionController,
                  maxLines: 4,

                  decoration: InputDecoration(
                    labelText: "Description",

                    filled: true,
                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// =========================
                /// TOTAL MARK
                /// =========================
                TextFormField(
                  controller: totalMarkController,
                  keyboardType: TextInputType.number,

                  decoration: InputDecoration(
                    labelText: "Total Mark",

                    filled: true,
                    fillColor: Colors.grey.shade100,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// =========================
                /// DATE
                /// =========================
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      initialDate: DateTime.now(),
                    );

                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },

                  child: Container(
                    width: double.infinity,

                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Text(
                      selectedDate == null
                          ? "Select Due Date"
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",

                      style: TextStyle(
                        color: selectedDate == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// =========================
                /// FILE
                /// =========================
                
                const SizedBox(height: 12),

               
                /// =========================
                /// FILE
                /// =========================
                const Text(
                  "Upload File",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 12),

                UploadBox(onTap: _showAssignmentPickerOptions),

                const SizedBox(height: 8),

                if (assignmentFiles.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: assignmentFiles.length,
                    itemBuilder: (context, index) {
                      final file = assignmentFiles[index];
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
                              onPressed: () => setState(
                                () => assignmentFiles.removeAt(index),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                FilePreviewWidget(
                  file: assignmentFiles.isNotEmpty
                      ? assignmentFiles.first
                      : null,
                  onRemove: () {
                    setState(() {
                      assignmentFiles.removeAt(0);
                    });
                  },
                ),

                const SizedBox(height: 24),

                /// =========================
                /// MODEL ANSWER
                /// =========================
                const Text(
                  "Model Answer File",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 12),

                UploadBox(
                  onTap: () {
                    _showPickerOptions((file) {
                      setState(() {
                        modelAnswerFile = file;
                      });
                    });
                  },
                ),

                FilePreviewWidget(
                  file: modelAnswerFile,

                  onRemove: () {
                    setState(() {
                      modelAnswerFile = null;
                    });
                  },
                ),

                const SizedBox(height: 40),

                /// =========================
                /// SUBMIT
                /// =========================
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

                    onPressed: () async {
                      await saveTask();
                    },

                    child: state is DoctorUploading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Submit",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
