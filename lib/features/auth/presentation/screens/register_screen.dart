import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/core/widgets/custom_button.dart';
import 'package:fairmark/core/widgets/custom_textfield.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_state.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  final nameController = TextEditingController();

  String? selectedRole;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Scaffold(
        body: Container(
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
                // Add your registration form here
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
                      hint: "Name",
                      controller: nameController,
                      isPassword: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Name is required";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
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
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.white, 
                      value: selectedRole,
                      items: const [
                        DropdownMenuItem(
                          value: "student",
                          child: Text(
                            "Student",
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                        DropdownMenuItem(
                          value: "doctor",
                          child: Text(
                            "Doctor",
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return "Please select a role";
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.background,
                        hintText: "Role",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                    BlocConsumer<AuthCubit, AuthState>(
                      listener: (context, state) async {
                        // if (state is AuthAuthenticated) {
                        //   final role = await context
                        //       .read<AuthCubit>()
                        //       .authRepository
                        //       .getUserRole();

                        //   if (!context.mounted) return;

                        //   if (role == "student") {
                        //     Navigator.pushReplacementNamed(
                        //       context,
                        //       AppRoutes.studentHome,
                        //     );
                        //   } else {
                        //     Navigator.pushReplacementNamed(
                        //       context,
                        //       AppRoutes.doctorHome,
                        //     );
                        //   }
                        // }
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.message)),
                          );
                        }
                      },
                      builder: (context, state) {
                        return CustomButton(
                          text: "Sign Up",
                          isLoading: state is AuthLoading,
                          onPressed: () {
                            context.read<AuthCubit>().register(
                              name: nameController.text,
                              email: emailController.text,
                              password: passwordController.text,
                              role: selectedRole ?? "",
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account?",
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.background),
                        ),
                        TextButton(
                          onPressed: () {
                            // Navigator.pushNamed(context, '/login');
                            Navigator.pushNamed(context, AppRoutes.login);
                          },
                          child: Text(
                            "Sign-in",
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.background,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
