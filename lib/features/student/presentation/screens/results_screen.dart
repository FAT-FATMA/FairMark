import 'package:fairmark/features/student/presentation/cubit/student_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/widgets/result_card.dart';
import 'package:fairmark/routes/app_routes.dart';


class StudentResultsScreen extends StatefulWidget {
  const StudentResultsScreen({super.key});

  @override
  State<StudentResultsScreen> createState() => _StudentResultsScreenState();
}

class _StudentResultsScreenState extends State<StudentResultsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StudentCubit>().loadResults();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentCubit, StudentState>(
      builder: (context, state) {
          // if (state is! StudentState) return const SizedBox();

        if (state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final displayList = state.gradedAssignments.isNotEmpty
            ? state.gradedAssignments
            : state.assignments
                  .where((a) => a.status == "graded" || a.status == "ai_graded")
                  .toList();
        return Scaffold(
          appBar: AppBar(title: const Text("Results"), centerTitle: true),

          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// STATS
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        "Total",
                        state.totalResults > 0
                            ? state.totalResults.toString()
                            : displayList.length.toString(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        "Passed",
                        state.passedResults > 0
                            ? state.passedResults.toString()
                            : displayList
                                  .where(
                                    (a) =>
                                        (a.score ?? 0) >= (a.totalMark * 0.5),
                                  )
                                  .length
                                  .toString(),
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        "Failed",
                        state.failedResults > 0
                            ? state.failedResults.toString()
                            : displayList
                                  .where(
                                    (a) => (a.score ?? 0) < (a.totalMark * 0.5),
                                  )
                                  .length
                                  .toString(),
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// LIST
                Expanded(
                  child: state.gradedAssignments.isEmpty
                      ? const Center(
                          child: Text(
                            "No graded assignments yet 📭",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: state.gradedAssignments.length,
                          itemBuilder: (context, index) {
                            final assignment = state.gradedAssignments[index];
                            return StudentResultCard(
                              assignment: assignment,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.studentResultDetails,
                                  arguments: assignment,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard(String title, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSubtitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
