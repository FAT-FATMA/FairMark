import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/student/data/models/student_model.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/cubit/student_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final coursesController = TextEditingController();

  bool initialized = false;

  @override
  void initState() {
    super.initState();
    context.read<StudentCubit>().loadResults();

    context.read<StudentCubit>().getStudentProfile();
  }

  @override
  void dispose() {
    coursesController.dispose();
    super.dispose();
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

      body: BlocBuilder<StudentCubit, StudentState>(
        builder: (context, state) {
          // if (state is! StudentState) return const SizedBox();

          /// ================= LOADING =================
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          /// ================= ERROR =================
          if (state.error != null) {
            return Center(child: Text(state.error!));
          }

          /// ================= PROFILE =================
          final profile = state.profile;

          if (profile == null) {
            return const Center(child: Text("No profile data"));
          }

          if (!initialized) {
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
                        profile.name.isEmpty ? "Student" : profile.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 18),

                      RichText(
                        text: TextSpan(
                          text: "Email: ",
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                          ),
                          children: [
                            TextSpan(
                              text: profile.email.isEmpty
                                  ? "Not Added"
                                  : profile.email,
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
                        "Exams Taken",
                        profile.examsTaken.toString(),
                      ),

                      const Divider(),

                      _buildStatRow("Passed", profile.passed.toString()),

                      const Divider(),

                      _buildStatRow("Failed", profile.failed.toString()),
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

  void _showEditDialog(StudentProfileModel profile) {
    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text("Edit Profile"),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: coursesController,

                  maxLines: 5,

                  decoration: const InputDecoration(
                    labelText: "Courses",
                    hintText: "Computer Vision, Cyber Security, AI",
                    helperText: "Separate courses with commas ",
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                final courses = coursesController.text
                    .split(RegExp(r'[,\n]'))
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();

                await context.read<StudentCubit>().updateStudentProfile(
                  courses: courses,
                );

                initialized = false;

                if (mounted) {
                  Navigator.pop(context);
                }
              },

              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }
}
