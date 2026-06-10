import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_submission_review.dart';
import 'package:fairmark/features/doctor/presentation/widgets/submission_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubmissionsScreen extends StatefulWidget {
  final AssignmentModel assignment;
  const SubmissionsScreen({super.key, required this.assignment});

  @override
  State<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().getSubmissions(widget.assignment.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: Text(widget.assignment.title), centerTitle: true),
      appBar: AppBar(
        title: Text(widget.assignment.title),
        centerTitle: true,
        actions: [
          BlocListener<DoctorCubit, DoctorState>(
            listener: (context, state) {
              if (state is DoctorPublishSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Results published successfully ✅"),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is DoctorError) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            child: TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text("Publish Results"),
                    content: const Text(
                      "Are you sure you want to publish results to all students?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<DoctorCubit>().publishResults(
                            widget.assignment.id,
                          );
                        },
                        child: const Text(
                          "Publish",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.publish, color: AppColors.primary),
              label: const Text(
                "Publish",
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }

          if (state is DoctorSubmissionsLoaded) {
            final submissions = state.submissions;
            final total = submissions.length;
            final submitted = submissions
                .where((s) => s.status != "not_submitted")
                .length;
            final notSubmitted = submissions
                .where((s) => s.status == "not_submitted")
                .length;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// STATS
                  Row(
                    children: [
                      _statCard(
                        "Total",
                        total.toString(),
                        color: AppColors.textPrimary,
                      ),
                      _statCard("Submitted", submitted.toString()),
                      _statCard(
                        "Not Submitted",
                        notSubmitted.toString(),
                        color: AppColors.failedNumber,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  /// LIST
                  Expanded(
                    child: submissions.isEmpty
                        ? const Center(
                            child: Text(
                              "No submissions yet 📭",
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: submissions.length,
                            itemBuilder: (context, index) {
                              final submission = submissions[index];
                              return SubmissionCard(
                                submission: submission,
                                onView: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: context.read<DoctorCubit>(),
                                        child: SubmissionReviewScreen(
                                          submissionId: submission.id,
                                          studentName: submission.studentName,
                                          assignmentTitle:
                                              widget.assignment.title,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _statCard(String title, String value, {Color? color}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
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
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: color ?? AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
