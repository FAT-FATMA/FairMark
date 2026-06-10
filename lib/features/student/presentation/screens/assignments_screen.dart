import 'package:fairmark/features/student/presentation/cubit/student_state.dart';
import 'package:fairmark/features/student/presentation/widgets/assignment_card.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/screens/submission_screen.dart';

class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  State<StudentAssignmentsScreen> createState() =>
      _StudentAssignmentsScreenState();
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen> {
  int currentIndex = 0;
  final PageController controller = PageController();

  

  void changeTab(int index) {
    setState(() => currentIndex = index);

    controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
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

        if (state.error != null) {
          return Scaffold(body: Center(child: Text(state.error!)));
        }

        return Scaffold(
          appBar: AppBar(title: const Text("Assignments"), centerTitle: true),

          body: Column(
            children: [
              /// Tabs
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_tab("Assignments", 0), _tab("Exams", 1)],
                ),
              ),

              /// Content
              Expanded(
                child: PageView(
                  controller: controller,
                  onPageChanged: (i) => setState(() => currentIndex = i),
                  children: [
                    _buildList(state.assignments),
                    _buildList(state.exams),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tab(String title, int index) {
    final selected = currentIndex == index;

    return GestureDetector(
      onTap: () => changeTab(index),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.primary : Colors.grey,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: selected ? 60 : 0,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildList(List assignments) {
    if (assignments.isEmpty) {
      return const Center(child: Text("No data 📭"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, i) {
        final a = assignments[i];

       
        return StudentTaskCard(
          title: a.title,
          dueDate: "${a.dueDate.day}/${a.dueDate.month}/${a.dueDate.year}",
          status: a.status,
          score: a.score,
          totalMark: a.totalMark,
          onSubmit: a.status == "not_submitted"
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<StudentCubit>(),
                        child: StudentSubmissionScreen(assignment: a),
                      ),
                    ),
                  );
                }
              : null,
          onViewResult:
              (a.status == "ai_graded" || a.status == "graded") &&
                  a.score != null
              ? () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.studentResultDetails,
                    arguments: a,
                  );
                }
              : null,
        );
      },
    );
  }
}
