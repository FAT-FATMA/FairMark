import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/core/widgets/custom_button.dart';
import 'package:fairmark/core/widgets/custom_textfield.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:fairmark/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetpassScreen extends StatelessWidget {
  ForgetpassScreen({super.key});

  final emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Scaffold(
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
                    const SizedBox(height: 40),
                    BlocConsumer<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is AuthResetPasswordSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Reset link sent")),
                          );
                          Navigator.pop(context);
                        }

                        if (state is AuthError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(state.message)),
                          );
                        }
                      },
                      builder: (context, state) {
                        return CustomButton(
                          text: "Send Reset Link",
                          isLoading: state is AuthLoading,
                          onPressed: () {
                            context.read<AuthCubit>().resetPassword(
                              emailController.text,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(
                          context,
                        ); // Go back to the previous screen
                      },
                      child: const Text(
                        'Back to Login',
                        style: TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
