
import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/cubit/student_state.dart';
import 'package:fairmark/features/student/presentation/screens/submission_screen.dart';
import 'package:fairmark/features/student/presentation/widgets/student_cards.dart';
import 'package:fairmark/features/student/presentation/widgets/student_task_card.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  String studentName = "";

  @override
  void initState() {
    super.initState();

    context.read<StudentCubit>().loadDashboard();

    loadStudentName();
  }

  Future<void> loadStudentName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      studentName = prefs.getString("name") ?? "Student";
    });
    print("Student Name: $studentName");
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,

        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: const [
                Text(
                  "FairMark",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),

                Text(
                  "AI Essay Grading System",
                  style: TextStyle(fontSize: 12, color: AppColors.textSubtitle),
                ),
              ],
            ),

            const Spacer(),

            IconButton(
              icon: const Icon(
                Icons.person_outline,
                color: AppColors.textPrimary,
              ),

              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.studentProfile);
              },
            ),
          ],
        ),
      ),

     
      body: BlocBuilder<StudentCubit, StudentState>(
        builder: (context, state) {
            // if (state is! StudentState) return const SizedBox();

          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(child: Text(state.error!));
          }

          final assignments = state.assignments;

          return Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  studentName.isEmpty
                      ? "Welcome back 👋"
                      : "Welcome back, $studentName 👋",
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    StudentStatCard(
                      title: "Pending Assignments",
                      value: state.pendingAssignments.toString(),
                    ),

                    StudentStatCard(
                      title: "Upcoming Exams",
                      value: state.upcomingExams.toString(),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: ListView.builder(
                    itemCount: assignments.length,

                    itemBuilder: (context, index) {
                      final assignment = assignments[index];

                      
                      return StudentHomeTaskCard(
                        title: assignment.title,
                        dueDate:
                            "${assignment.dueDate.day}/${assignment.dueDate.month}/${assignment.dueDate.year}",
                        status: assignment.status,
                        score: assignment.score,
                        totalMark: assignment.totalMark,
                        onSubmit: assignment.status == "not_submitted"
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: context.read<StudentCubit>(),
                                      child: StudentSubmissionScreen(
                                        assignment: assignment,
                                      ),
                                    ),
                                  ),
                                );
                              }
                            : null,
                        onViewResult:
                            (assignment.status == "ai_graded" ||
                                    assignment.status == "graded") &&
                                assignment.score != null
                            ? () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.studentResultDetails,
                                  arguments: assignment,
                                );
                              }
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
