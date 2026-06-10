import 'package:fairmark/features/student/presentation/screens/assignments_screen.dart';
import 'package:fairmark/features/student/presentation/screens/results_screen.dart';
import 'package:fairmark/features/student/presentation/screens/student_home_screen.dart';
import 'package:flutter/material.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() => _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  int currentIndex = 0;

  final screens = [
    const StudentHomeScreen(),
    const StudentAssignmentsScreen(),
    const StudentResultsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            label: "Assignments",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            label: "Results",
          ),
        ],
      ),
    );
  }
}
