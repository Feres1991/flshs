import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:my_school/controllers/bottom_nav_controller.dart';
import 'package:my_school/features/class_routine/class_routine_screen.dart';
import 'package:my_school/features/examination/examination_screen.dart';
import 'package:my_school/screens/calendar/calendar_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/screens/home_screen.dart';
import 'package:my_school/screens/profile/profile_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:get/get.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  late final BottomNavController _navController;

  final List<BottomNavItem> _screens = bottomNavItems;

  @override
  void initState() {
    super.initState();
    // BottomNavController est déjà enregistré via MyAppBindings
    _navController = Get.put(BottomNavController());
  }

  Future<bool> _showExitDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.bg,
            title: Text(AppText.exitAppTitle),
            content: Text(AppText.exitAppMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(AppText.no),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(AppText.yes),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final shouldExit = await _showExitDialog();
        if (shouldExit) SystemNavigator.pop();
      },
      child: Obx(() {
        final selectedIndex = _navController.selectedIndex.value;
        return Scaffold(
          backgroundColor: AppColors.bg,
          body: _screens[selectedIndex].screen,
          bottomNavigationBar: SafeArea(
            top: false,
            child: SizedBox(
              height: 60.h,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: 0,
                    left: 10,
                    right: 10,
                    child: ClipPath(
                      clipper: BottomNavClipper(selectedIndex: selectedIndex, itemCount: _screens.length),
                      child: Container(
                        height: 60.h,
                        decoration: BoxDecoration(
                          color: Color(0xFF00897B),
                          borderRadius: BorderRadius.circular(15.sp),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 10,
                    right: 10,
                    child: SizedBox(
                      height: 60.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(5, (index) => _buildNavItem(index: index, selectedIndex: selectedIndex)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNavItem({required int index, required int selectedIndex}) {
    final isSelected = selectedIndex == index;
    return InkWell(
      onTap: () => _navController.changePage(index),
      borderRadius: BorderRadius.circular(50),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: isSelected ? Matrix4.translationValues(0, -16, 0) : Matrix4.identity(),
        child: Container(
          width: 65.w,
          height: 65.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? Color(0xFF00897B) : Colors.transparent,
            border: isSelected ? Border.all(width: 6.sp, color: AppColors.white) : null,
          ),
          child: Center(
            child: SvgPicture.asset(
              _screens[index].iconPath,
              width: 25.w,
              height: 25.h,
              colorFilter: ColorFilter.mode(
                isSelected ? AppColors.white : AppColors.muted,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BottomNavClipper extends CustomClipper<Path> {
  final int selectedIndex;
  final int itemCount;

  BottomNavClipper({required this.selectedIndex, required this.itemCount});

  @override
  Path getClip(Size size) {
    final path = Path();

    // Calculate selected item position
    final itemWidth = size.width / itemCount;
    final selectedCenter = (selectedIndex + 0.5) * itemWidth;
    final notchRadius = 32.0;
    const notchDepth = 20.0;

    // Start from top-left corner
    path.moveTo(0, 0);
    path.lineTo(selectedCenter - notchRadius - 15, 0);

    // Smooth inward curve (left)
    path.quadraticBezierTo(selectedCenter - notchRadius, 0, selectedCenter - notchRadius + 6, notchDepth.w);

    // Bottom arc (center dip)
    path.quadraticBezierTo(selectedCenter, notchDepth.h + 4, selectedCenter + notchRadius - 6, notchDepth.h);

    // Outward curve (right)
    path.quadraticBezierTo(selectedCenter + notchRadius.w, 0, selectedCenter + notchRadius.w + 15, 0);

    // rest of bar
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height); // Back to start
    path.close();

    return path;
  }

  @override
  bool shouldReclip(BottomNavClipper oldClipper) {
    return oldClipper.selectedIndex != selectedIndex;
  }
}

class BottomNavItem {
  final String iconPath;
  final Widget screen;

  BottomNavItem({required this.iconPath, required this.screen});
}

final List<BottomNavItem> bottomNavItems = [
  BottomNavItem(iconPath: IconPath.home, screen: HomeScreen()),
  BottomNavItem(iconPath: IconPath.homework, screen: const CalendarScreen()),
  BottomNavItem(iconPath: IconPath.classRoutine, screen: ClassRoutineScreen()),
  BottomNavItem(iconPath: IconPath.examination, screen: ExaminationScreen()),
  BottomNavItem(iconPath: IconPath.user, screen: ProfileScreen()),
];
