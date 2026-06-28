import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/screens/bottom_nav_screen.dart';
import 'package:my_school/screens/auth_screens/login_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/widgets/app_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // final splashDelay = Future.delayed(const Duration(seconds: 3)); // Wait at least 3 seconds (runs concurrently with login check)

    await Future.wait([
      authController.loadUser(), // Load the   user if valid token
    ]);

    // await splashDelay; // Ensure the splash screen shows for at least 3 seconds

    Get.off(() => authController.isLoggedIn ? const BottomNavScreen() : const LoginScreen()); // Navigate to BottomNavScreen if user is logged in, otherwise navigate to LoginScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: const Center(child: AppLogo(dark: true)),
    );
  }
}
