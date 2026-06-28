import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/features/notification/notification_screen.dart';
import 'package:my_school/screens/auth_screens/login_screen.dart';
import 'package:my_school/screens/password/change_password_screen.dart';
import 'package:my_school/screens/profile/complete_profile_screen.dart';
import 'package:my_school/screens/demandes/demandes_list_screen.dart';
import 'package:my_school/utils/strings.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  Widget buildMenuItem(String title, IconData icon, VoidCallback onTap, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
            alignment: Alignment.center,
            child: Text(
              title,
              style: TextStyle(
                color: Color(0xFF4A90E2),
                fontSize: 15,
                fontWeight: FontWeight.bold
                ,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = buildProfileMenus();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Menus principaux
          ...List.generate(menus.length, (index) {
            final item = menus[index];
            final isLast = index == menus.length - 1;
            return buildMenuItem(item['title'], item['icon'], item['onTap'], isLast: isLast);
          }),

          // Bouton de déconnexion
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: InkWell(
              onTap: () async {
                final controller = Get.find<AuthController>();
                final success = await controller.logout();
                if (success) Get.off(() => const LoginScreen());
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Color(0xFF4A90E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  AppText.logout,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<Map<String, dynamic>> buildProfileMenus() {
  return [
    {
      'title': AppText.profile,
      'icon': Icons.person_outline,
      'onTap': () => Get.to(() => const CompleteProfileScreen()),
    },
    {
      'title': 'Demande en ligne',
      'icon': Icons.computer_outlined,
      'onTap': () => Get.to(() =>   DemandesListScreen()),
    },
   /* {
      'title': AppText.notification,
      'icon': Icons.notifications_none_outlined,
      'onTap': () => Get.to(() => const NotificationScreen()),
    },
    {
      'title': AppText.changePassword,
      'icon': Icons.lock_outline,
      'onTap': () => Get.to(() => const ChangePasswordScreen()),
    },*/
  ];
}
