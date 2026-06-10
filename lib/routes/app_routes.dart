import 'package:fairmark/core/network/dio_helper.dart';
import 'package:fairmark/features/auth/presentation/screens/forgetpass_screen.dart';
import 'package:fairmark/features/doctor/data/models/assignment_model.dart';
import 'package:fairmark/features/doctor/data/repositories/doctor_repository.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/doctor/presentation/screens/assignment_submission.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_main_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_profile_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/doctor_results_details_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/result_ranking_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/results_screen.dart';
import 'package:fairmark/features/doctor/presentation/screens/upload_task_screen.dart';
import 'package:fairmark/features/student/data/models/assignment_model.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/features/student/presentation/screens/profile_screen.dart';
import 'package:fairmark/features/student/presentation/screens/result_details_screen.dart';
import 'package:fairmark/features/student/presentation/screens/student_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:fairmark/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:fairmark/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:fairmark/features/auth/presentation/screens/login_screen.dart';
import 'package:fairmark/features/auth/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgetpass = '/forgetpass';
  static const String studentHome = "/studentHome";
  static const String doctorHome = "/doctorHome";
  static const String resultRanking = "/resultRanking";
  static const String logout = "/logout";
  static const String doctorProfile = "/doctorProfile";
  static const String uploadTask = "/uploadTask";
  static const String results = "/results";
  static const String studentProfile = "/studentProfile";
  static const String studentResultDetails = "/studentResultDetails";
  static const String doctorSubmissions = "/doctorSubmissions";
  static const String doctorResultsDetails = "/doctorResultsDetails";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case welcome:
        return MaterialPageRoute(builder: (_) => WelcomeScreen());

      case login:
        return MaterialPageRoute(builder: (_) => LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => RegisterScreen());

      case forgetpass:
        return MaterialPageRoute(builder: (_) => ForgetpassScreen());

      
      case doctorHome:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) =>
                DoctorCubit(DoctorRepository(DioHelper.dio))..loadAssignments(),
            child: const DoctorMainScreen(),
          ),
        );

      
      case doctorSubmissions:
        final assignment = settings.arguments as AssignmentModel;
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<DoctorCubit>(), // ← ضيفي دي
            child: SubmissionsScreen(assignment: assignment),
          ),
        );

      
      case studentHome:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => StudentCubit(DioHelper.dio),
            child: const StudentMainScreen(),
          ),
        );

     
      case AppRoutes.resultRanking:
        final title = (settings.arguments as String?) ?? '';
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<DoctorCubit>(),
            child: ResultRankingScreen(title: title),
          ),
        );

      case uploadTask:
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<DoctorCubit>(),
            child: const UploadTaskScreen(),
          ),
        );

      case results:
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<DoctorCubit>(),
            child: const ResultsScreen(),
          ),
        ); /////<<<<<<<
      case logout:
        return MaterialPageRoute(builder: (_) => LoginScreen());

      case doctorProfile:
        return MaterialPageRoute(builder: (_) => const DoctorProfileScreen());

      case studentProfile:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => StudentCubit(DioHelper.dio),
            child: const StudentProfileScreen(),
          ),
        );

    
      case studentResultDetails:
        final assignment = settings.arguments as StudentAssignmentModel?;
        if (assignment == null) {
          return MaterialPageRoute(
            builder: (_) =>
                const Scaffold(body: Center(child: Text("No data found"))),
          );
        }

        return MaterialPageRoute(
          builder: (_) => ResultDetailsScreen(assignment: assignment),
        );
      case doctorResultsDetails:
        final assignment = settings.arguments as AssignmentModel;
        return MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: context.read<DoctorCubit>(),
            child: DoctorResultsDetailsScreen(assignment: assignment),
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("No Route Found"))),
        );
    }
  }
}
