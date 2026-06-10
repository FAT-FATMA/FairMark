import 'dart:io';
import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final departmentController = TextEditingController();
  final coursesController = TextEditingController();
  bool initialized = false;

  @override
  void initState() {
    super.initState();

    context.read<DoctorCubit>().getDoctorProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,

        title: const Text(
          "Profile",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorProfileLoaded) {
            final profile = state.profile;


            if (!initialized) {
              departmentController.text = profile.department;

              coursesController.text = profile.courses.join(",");

              initialized = true;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Column(
                children: [
                  /// =========================
                  /// USER DETAILS
                  /// =========================
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),

                      border: Border.all(
                        color: AppColors.primary.withOpacity(.2),
                      ),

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            const Text(
                              "User details",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),

                            TextButton.icon(
                              onPressed: () {
                                _showEditDialog(profile);
                              },

                              icon: const Icon(Icons.edit_outlined, size: 18),

                              label: const Text("Edit profile"),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Text(
                          "Dr. ${profile.name}",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 18),

                        RichText(
                          text: TextSpan(
                            text: "Department: ",
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                            ),
                            children: [
                              TextSpan(
                                text: profile.department.isEmpty
                                    ? "Not Added"
                                    : profile.department,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// =========================
                  /// STATS
                  /// =========================
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),

                      border: Border.all(
                        color: AppColors.primary.withOpacity(.2),
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        _buildStatRow(
                          "Active Exams",
                          profile.activeExams.toString(),
                        ),

                        const Divider(),

                        _buildStatRow(
                          "Assignments",
                          profile.assignments.toString(),
                        ),

                        const Divider(),

                        _buildStatRow(
                          "Pending Grading",
                          profile.pendingGrading.toString(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// =========================
                  /// COURSES
                  /// =========================
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),

                      border: Border.all(
                        color: AppColors.primary.withOpacity(.2),
                      ),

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
                        const Text(
                          "My Courses",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (profile.courses.isEmpty)
                          const Text("No courses added yet"),

                        ...profile.courses.map(
                          (course) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.menu_book_outlined,
                                  color: AppColors.primary,
                                ),

                                const SizedBox(width: 12),

                                Text(
                                  course,
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// =========================
                  /// ACCOUNT
                  /// =========================
                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),

                      border: Border.all(
                        color: AppColors.primary.withOpacity(.2),
                      ),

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
                        const Text(
                          "Account",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 20),

                        InkWell(
                          onTap: () async {
                            await context.read<AuthCubit>().logout(context);
                          },

                          child: const Row(
                            children: [
                              Icon(Icons.logout, color: Colors.red),

                              SizedBox(width: 12),

                              Text(
                                "Logout",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildStatRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),

      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, color: AppColors.textPrimary),
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(profile) {
    // controllers إضافية للماتريل
    final materialTitleController = TextEditingController();
    final materialTextController = TextEditingController();
    List<File> materialFiles = [];
    String selectedCourseForMaterial = '';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text("Edit Profile"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Department
                    TextField(
                      controller: departmentController,
                      decoration: const InputDecoration(
                        labelText: "Department",
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// Courses
                    TextField(
                      controller: coursesController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: "Courses",
                        hintText: "Computer Vision, Cyber Security, AI",
                        helperText: "Separate courses with commas",
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),

                    /// Upload Material Section
                    const Text(
                      "Upload Course Material",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Select a course to upload material for AI grading",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),

                    const SizedBox(height: 12),

                    /// Course selector من اللي كتبه
                    Builder(
                      builder: (_) {
                        final courses = coursesController.text
                            .split(RegExp(r'[,\n]'))
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();

                        if (courses.isEmpty) {
                          return const Text(
                            "Add courses above first",
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          );
                        }

                        return DropdownButtonFormField<String>(
                          value: selectedCourseForMaterial.isEmpty
                              ? null
                              : courses.contains(selectedCourseForMaterial)
                              ? selectedCourseForMaterial
                              : null,
                          hint: const Text("Select Course"),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: courses
                              .map(
                                (c) =>
                                    DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                          onChanged: (val) {
                            setDialogState(() {
                              selectedCourseForMaterial = val ?? '';
                              materialTitleController.text =
                                  "$val Course Material";
                            });
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    /// Material Title
                    TextField(
                      controller: materialTitleController,
                      decoration: const InputDecoration(
                        labelText: "Material Title",
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// Material Text (optional)
                    TextField(
                      controller: materialTextController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Material Text (optional)",
                        hintText: "Or upload files below",
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// Files
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade100,
                        foregroundColor: AppColors.primary,
                      ),
                      icon: const Icon(Icons.upload_file),
                      label: Text(
                        materialFiles.isEmpty
                            ? "Upload Files (PDF/Image)"
                            : "${materialFiles.length} file(s) selected",
                      ),
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf'],
                          allowMultiple: true,
                        );
                        if (result != null) {
                          setDialogState(() {
                            materialFiles = result.files
                                .where((f) => f.path != null)
                                .map((f) => File(f.path!))
                                .toList();
                          });
                        }
                      },
                    ),

                    if (materialFiles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...materialFiles.map(
                        (f) => Text(
                          "• ${f.path.split('/').last}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    /// Upload Material Button
                    BlocListener<DoctorCubit, DoctorState>(
                      listener: (context, state) {
                        if (state is DoctorMaterialUploadSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Material uploaded successfully ✅"),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: selectedCourseForMaterial.isEmpty
                              ? null
                              : () {
                                  if (materialTitleController.text
                                      .trim()
                                      .isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Please add a material title",
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  context.read<DoctorCubit>().uploadMaterial(
                                    course: selectedCourseForMaterial,
                                    title: materialTitleController.text.trim(),
                                    files: materialFiles.isNotEmpty
                                        ? materialFiles
                                        : null,
                                    materialText:
                                        materialTextController.text
                                            .trim()
                                            .isEmpty
                                        ? null
                                        : materialTextController.text.trim(),
                                  );
                                },
                          child: const Text(
                            "Upload Material",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final courses = coursesController.text
                        .split(RegExp(r'[,\n]'))
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();
                    await context.read<DoctorCubit>().updateDoctorProfile(
                      department: departmentController.text,
                      courses: courses,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
