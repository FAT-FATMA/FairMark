import 'package:fairmark/core/constants/colors.dart';
import 'package:fairmark/core/widgets/custom_button.dart';
import 'package:fairmark/routes/app_routes.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/brain.png', height: 60),
            Text(
              ' FairMark',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset('assets/images/image.png', width: 380, height: 250),
            const SizedBox(height: 30),
            Text(
              'FairMark',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 15),
            Text(
              'A smarter way to evaluate and support students.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSubtitle),
            ),
            Spacer(),
            CustomButton(
              text: 'Login',
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Sign Up',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.register);
              },
              isOutlined: true,
            ),
          ],
        ),
      ),
    );
  }
}
