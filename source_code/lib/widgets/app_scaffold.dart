import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/bottom_nav_controller.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/image.dart';

/// Widget wrapper à utiliser sur toutes les pages internes (sauf auth)
/// Il affiche la BottomNavBar persistante en bas de chaque page.
class AppScaffold extends StatelessWidget {
  final Widget child;
  final PreferredSizeWidget? appBar;
  final Color? backgroundColor;
  final bool showBottomNav;

  const AppScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.backgroundColor,
    this.showBottomNav = true,
  });

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<BottomNavController>();

    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.bg,
      appBar: appBar,
      body: child,
      bottomNavigationBar: showBottomNav
          ? SafeArea(
        top: false,
        child: Obx(() {
          final selectedIndex = navController.selectedIndex.value;
          return SizedBox(
            height: 60.h,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Navigation bar with moving notch
                Positioned(
                  bottom: 0,
                  left: 10,
                  right: 10,
                  child: ClipPath(
                    clipper: _BottomNavClipper(
                        selectedIndex: selectedIndex, itemCount: _navItems.length),
                    child: Container(
                      height: 60.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00897B),
                        borderRadius: BorderRadius.circular(15.sp),
                      ),
                    ),
                  ),
                ),
                // Navigation items
                Positioned(
                  bottom: 0,
                  left: 10,
                  right: 10,
                  child: SizedBox(
                    height: 60.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        _navItems.length,
                        (index) => _buildNavItem(
                          index: index,
                          selectedIndex: selectedIndex,
                          navController: navController,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      )
          : null,
    );
  }

  Widget _buildNavItem({
    required int index,
    required int selectedIndex,
    required BottomNavController navController,
  }) {
    final isSelected = selectedIndex == index;
    return InkWell(
      onTap: () {
        navController.changePage(index);
        // Revenir à BottomNavScreen (qui affiche la page correspondante)
        Get.until((route) => route.isFirst);
      },
      borderRadius: BorderRadius.circular(50),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform:
            isSelected ? Matrix4.translationValues(0, -16, 0) : Matrix4.identity(),
        child: Container(
          width: 65.w,
          height: 65.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? const Color(0xFF00897B) : Colors.transparent,
            border: isSelected
                ? Border.all(width: 6.sp, color: AppColors.white)
                : null,
          ),
          child: Center(
            child: SvgPicture.asset(
              _navItems[index],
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

  static final List<String> _navItems = [
    IconPath.home,
    IconPath.homework,
    IconPath.classRoutine,
    IconPath.examination,
    IconPath.user,
  ];
}

class _BottomNavClipper extends CustomClipper<Path> {
  final int selectedIndex;
  final int itemCount;

  _BottomNavClipper({required this.selectedIndex, required this.itemCount});

  @override
  Path getClip(Size size) {
    final path = Path();
    final itemWidth = size.width / itemCount;
    final selectedCenter = (selectedIndex + 0.5) * itemWidth;
    const notchRadius = 32.0;
    const notchDepth = 20.0;

    path.moveTo(0, 0);
    path.lineTo(selectedCenter - notchRadius - 15, 0);
    path.quadraticBezierTo(
        selectedCenter - notchRadius, 0, selectedCenter - notchRadius + 6, notchDepth);
    path.quadraticBezierTo(
        selectedCenter, notchDepth + 4, selectedCenter + notchRadius - 6, notchDepth);
    path.quadraticBezierTo(
        selectedCenter + notchRadius, 0, selectedCenter + notchRadius + 15, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(_BottomNavClipper oldClipper) {
    return oldClipper.selectedIndex != selectedIndex;
  }
}

