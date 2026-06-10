import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/core/widgets/custom_button.dart';
import 'package:fairmark/core/widgets/custom_textfield.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_state.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              Image.asset('assets/images/log.png', height: 140),
              // Add your login form here
              Text(
                'FairMark',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.background,
                ),
              ),
              Text(
                'Ai Essay Question Answering',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.background),
              ),
              const SizedBox(height: 50),
              Column(
                children: [
                  CustomTextFormField(
                    hint: "Email",
                    controller: emailController,
                    isPassword: false,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Email is required";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomTextFormField(
                    hint: "Password",
                    controller: passwordController,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Password is required";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () {
                        // Handle forgot password logic here
                        Navigator.pushNamed(context, AppRoutes.forgetpass);
                      },
                      child: const Text(
                        "Forgot Password?",
                        style: TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 50),
              BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) async {
                 
                  if (state is AuthAuthenticated) {
                    final role = state.role;

                    if (role == "student") {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.studentHome,
                      );
                    } else {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.doctorHome,
                      );
                    }
                  }

                  if (state is AuthError) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.message)));
                  }
                },

                builder: (context, state) {
                  return CustomButton(
                    text: "Login",
                    isLoading: state is AuthLoading,
                    onPressed: () {
                      context.read<AuthCubit>().login(
                        email: emailController.text,
                        password: passwordController.text,
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  // Handle forgot password logic here
                  Navigator.pushNamed(context, '/register');
                },
                child: const Text(
                  "Don't have an account? Sign Up",
                  style: TextStyle(
                    color: AppColors.background,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      // Handle forgot password logic here
                    },
                    child: Text(
                      "Login with Google",
                      style: TextStyle(
                        color: AppColors.background,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.g_mobiledata_outlined,
                      size: 44,
                      color: AppColors.background,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
