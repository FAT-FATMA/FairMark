import 'package:fairmark/core/network/dio_helper.dart';
import 'package:fairmark/core/theme/app_theme.dart';
import 'package:fairmark/features/auth/data/auth_repository.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/doctor/data/repositories/doctor_repository.dart';
import 'package:fairmark/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:fairmark/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:fairmark/features/student/presentation/cubit/student_cubit.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(AuthRepository())),
        BlocProvider(
          create: (_) => DoctorCubit(DoctorRepository(DioHelper.dio)),
        ),
        BlocProvider(create: (_) => StudentCubit(DioHelper.dio)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        
        home: const SplashScreen(), 
        
        onGenerateRoute: AppRoutes.generateRoute, 
      ),
    );
  }
}
