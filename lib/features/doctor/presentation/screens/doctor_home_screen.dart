import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_results_details_screen.dart';
// import 'package:fairmark/features/doctor/presentation/screens/result_ranking_screen.dart';
import 'package:fairmark/features/doctor/presentation/widgets/assignment_card.dart';
import 'package:fairmark/features/doctor/presentation/widgets/stats_card.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  String doctorName = "";

  @override
  void initState() {
    super.initState();

    context.read<DoctorCubit>().loadAssignments();

    loadName();
  }

  Future<void> loadName() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      doctorName = prefs.getString("name") ?? "";
    });

    print("DOCTOR NAME => $doctorName");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "FairMark",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Text(
                  "AI Essay Grading System",
                  style: TextStyle(fontSize: 12, color: AppColors.textSubtitle),
                ),
              ],
            ),

            const Spacer(),

            IconButton(
              icon: const Icon(
                Icons.person_outline_sharp,
                color: AppColors.textPrimary,
                size: 33,
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.doctorProfile);
              },
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: BlocBuilder<DoctorCubit, DoctorState>(
          builder: (context, state) {
            if (state is DoctorLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is DoctorLoaded) {
              return _buildContent(context, state);
            }

            if (state is DoctorError) {
              return Center(child: Text(state.message));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, DoctorLoaded state) {
    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          /// HEADER
          Text(
            doctorName.isEmpty
                ? "Welcome back 👋"
                : "Welcome back, Dr.$doctorName 👋",

            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          /// STATS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              StatCard(
                title: "Pending Grading",
                value: state.pending.toString(),
              ),

              StatCard(title: "Active Exams", value: state.active.toString()),
            ],
          ),

          const SizedBox(height: 30),

          /// RECENT EXAMS
          const Text(
            "Recent Exams",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: ListView.builder(
              itemCount: state.assignments.length,

              itemBuilder: (context, index) {
                final item = state.assignments[index];

                return AssignmentCard(
                  assignment: item,

                  onPressed: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<DoctorCubit>(),

                          // child: ResultRankingScreen(title: item.title),
                          child: DoctorResultsDetailsScreen(assignment: item),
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
}
