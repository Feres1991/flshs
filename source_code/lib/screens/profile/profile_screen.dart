import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/screens/profile/profile_top_section.dart';
import 'package:my_school/screens/profile/profile_menu.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Educa.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: RefreshIndicator(
          onRefresh: () async {
            print('🔄 Pull-to-refresh déclenché dans ProfileScreen');
            await authController.loadUser();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              ProfileTopSection(), // includes image, name, type, stats
              ProfileMenu(),
            ],
          ),
        ),
      ),
    );
  }
}
