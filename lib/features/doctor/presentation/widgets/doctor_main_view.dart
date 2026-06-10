import 'package:fairmark/features/doctor/presentation/screens/assignments_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_home_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/results_screen.dart';
import 'package:flutter/material.dart';

class DoctorMainView extends StatefulWidget {
  const DoctorMainView({super.key}  );

  @override
  State<DoctorMainView> createState() => DoctorMainViewState();
}

class DoctorMainViewState extends State<DoctorMainView> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DoctorHomeScreen(),
    AssignmentsScreen(),
    ResultsScreen(),
    
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF225DBD),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Assignments",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Results",
          ),
        ],
      ),
    );
  }
}
