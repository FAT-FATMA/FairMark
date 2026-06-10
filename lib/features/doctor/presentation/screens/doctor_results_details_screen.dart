import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DoctorResultsDetailsScreen extends StatefulWidget {
  final AssignmentModel assignment;
  const DoctorResultsDetailsScreen({super.key, required this.assignment});

  @override
  State<DoctorResultsDetailsScreen> createState() =>
      _DoctorResultsDetailsScreenState();
}

class _DoctorResultsDetailsScreenState
    extends State<DoctorResultsDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().getResultsDetails(widget.assignment.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.assignment.title), centerTitle: true),
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }

          if (state is DoctorResultsDetailsLoaded) {
            final data = state.details;
            final stats = data['stats'] ?? {};
            final rows = data['rows'] as List? ?? [];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// STATS CARDS
                  Row(
                    children: [
                      _statCard(
                        "Avg Score",
                        "${stats['avgScore'] ?? 0}/${data['totalMark']}",
                      ),
                      const SizedBox(width: 8),
                      _statCard(
                        "Highest",
                        "${stats['highestScore'] ?? 0}",
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _statCard(
                        "Lowest",
                        "${stats['lowestScore'] ?? 0}",
                        color: Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      _statCard(
                        "Avg Similarity",
                        "${stats['avgSimilarity'] ?? 0}%",
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      _statCard("Submitted", "${data['attemptedCount'] ?? 0}"),
                    ],
                  ),

                  const SizedBox(height: 24),

                  /// STUDENTS LIST
                  const Text(
                    "Students Results",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...rows.map((row) => _studentRow(row)),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _studentRow(Map<String, dynamic> row) {
    final score = row['score'] ?? 0;
    final outOf = row['outOf'] ?? 0;
    final similarity = row['similarity'];
    final isPassed = outOf > 0 && (score / outOf) >= 0.5;
    final hasSimilarity = similarity != null && (similarity as num) > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          /// Name + Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  row['studentName'] ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPassed
                      ? Colors.green.withOpacity(.15)
                      : Colors.red.withOpacity(.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPassed ? "Passed" : "Failed",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPassed ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          /// Score
          Row(
            children: [
              const Icon(Icons.score, size: 14, color: AppColors.textSubtitle),
              const SizedBox(width: 4),
              Text(
                "Score: $score / $outOf",
                style: TextStyle(
                  fontSize: 13,
                  color: isPassed ? AppColors.primary : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),

              if (hasSimilarity) ...[
                const SizedBox(width: 16),
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  "Similarity: $similarity%",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, {Color? color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSubtitle,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color ?? AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
