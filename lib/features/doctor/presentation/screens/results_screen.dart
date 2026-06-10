import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final PageController _controller = PageController();
  int selectedTab = 0;
  final List<String> tabs = ["All", "Exams", "Assignments"];

  @override
  void initState() {
    super.initState();
    context.read<DoctorCubit>().getResultsRanking();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void changeTab(int index) {
    setState(() => selectedTab = index);
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  List<AssignmentModel> _filterResults(
    List<AssignmentModel> results,
    String tab,
  ) {
    if (tab == "All") return results;
    final type = tab == "Exams" ? "exam" : "assignment";
    return results.where((r) => r.kind == type).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Results"), centerTitle: true),
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          if (state is DoctorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorError) {
            return Center(child: Text(state.message));
          }

          if (state is DoctorResultsLoaded) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  /// TABS
                  SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(tabs.length, (index) {
                        final isSelected = selectedTab == index;
                        return GestureDetector(
                          onTap: () => changeTab(index),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tabs[index],
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 3,
                                width: isSelected ? 40 : 0,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// CONTENT
                  Expanded(
                    child: PageView(
                      controller: _controller,
                      onPageChanged: (index) =>
                          setState(() => selectedTab = index),
                      children: tabs.map((tab) {
                        final filtered = _filterResults(state.results, tab);

                        if (filtered.isEmpty) {
                          return const Center(
                            child: Text(
                              "No results yet 📭",
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return _resultCard(context, item);
                          },
                        );
                      }).toList(),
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

  Widget _resultCard(BuildContext context, AssignmentModel item) {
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

          /// Stats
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

          /// Button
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
                  AppRoutes.doctorSubmissions,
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
