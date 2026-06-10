import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultRankingScreen extends StatefulWidget {
  final String title;
  const ResultRankingScreen({super.key, required this.title});

  @override
  State<ResultRankingScreen> createState() => _ResultRankingScreenState();
}

class _ResultRankingScreenState extends State<ResultRankingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().getResultsRanking();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Results Ranking"), centerTitle: true),
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }

          if (state is DoctorResultsLoaded) {
            final results = state.results;

            if (results.isEmpty) {
              return const Center(
                child: Text(
                  "No results yet 📭",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final item = results[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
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
                      /// Title + Type
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.kind.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// Stats Row
                      Row(
                        children: [
                          _infoChip(
                            Icons.people_outline,
                            "${item.attemptedCount} submitted",
                          ),
                          const SizedBox(width: 12),
                          _infoChip(
                            Icons.check_circle_outline,
                            "${item.graded} graded",
                            color: Colors.green,
                          ),
                          const SizedBox(width: 12),
                          _infoChip(
                            Icons.pending_outlined,
                            "${item.pending} pending",
                            color: Colors.orange,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// Due Date + Total Mark
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: AppColors.textSubtitle,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Due: ${item.dueDate.day}/${item.dueDate.month}/${item.dueDate.year}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSubtitle,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            "Total: ${item.totalMark} marks",
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSubtitle,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// View Submissions Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.doctorResultsDetails,
                              arguments: item,
                            );
                          },
                          child: const Text(
                            "View Submissions",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color ?? AppColors.textSubtitle),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color ?? AppColors.textSubtitle,
          ),
        ),
      ],
    );
  }
}
