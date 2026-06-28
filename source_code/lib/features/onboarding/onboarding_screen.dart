import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/features/onboarding/models/slider_model.dart';
import 'package:my_school/features/onboarding/onboarding_controller.dart';
import 'package:my_school/screens/auth_screens/login_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/app_logo.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final OnboardingController controller = Get.put(OnboardingController());
  double currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        backgroundColor: controller.isLoading ? AppColors.primary : AppColors.bg,
        body: _body(),
      );
    });
  }

  Widget _body() {
    if (controller.isLoading) return const Center(child: AppLogo());
    if (controller.sliders.isEmpty) return LoginScreen();

    final sliders = controller.sliders;

    final isLast = currentIndex == sliders.length - 1;

    return SafeArea(
      child: Padding(
        padding: REdgeInsets.symmetric(horizontal: 24).r,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// Onboarding Slides
            _slideContainer(sliders),

            /// Dots + Buttons Section (fixed to bottom with spacing)
            Column(
              children: [
                if (!isLast)
                  DotsIndicator(
                    dotsCount: sliders.length,
                    position: currentIndex,
                    decorator: DotsDecorator(
                      color: Colors.grey.shade300,
                      activeColor: AppColors.primary,
                      size: Size(8.0.w, 8.0.h),
                      activeSize: Size(24.0.w, 8.0.h),
                      shape: const CircleBorder(),
                      activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0).r),
                    ),
                  ),

                SizedBox(height: 40.h),

                // navigation buttons
                _buttons(isLast),

                SizedBox(height: 24.h), // Exactly 24px from bottom
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slideContainer(List<SliderModel> sliders) {
    return Expanded(
      child: PageView.builder(
        controller: _pageController,
        itemCount: sliders.length,
        onPageChanged: (index) => setState(() => currentIndex = index.toDouble()),
        itemBuilder: (context, index) {
          final slide = sliders[index];
          // return _showSlide(slide);
          // (scrollable to avoid overflow)
          return SingleChildScrollView(child: _showSlide(slide));
        },
      ),
    );
  }

  Widget _showSlide(SliderModel slide) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(height: ScreenUtil().screenHeight < 700 ? 80.h : 120.h),
        // CircularNetworkImage(slide.imageUrl, size: 320.w, fit: BoxFit.cover),
        _showImage(slide.imageUrl),

        SizedBox(height: 40.h),
        Text(slide.title, textAlign: TextAlign.center, style: AppStyles.titleText.copyWith(fontSize: 25.sp)),
        SizedBox(height: 16.h),
        Text(slide.description, textAlign: TextAlign.center, style: AppStyles.font()),
        SizedBox(height: 32.h),
      ],
    );
  }

  Widget _showImage(String imageUrl) {
    final loader = CircularProgressIndicator(color: Colors.white, strokeWidth: 2);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.w),
      child: Image.network(
        imageUrl,
        width: double.infinity,
        // width: 320.w, height: 320.h,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, loadingProgress) => (loadingProgress == null) ? child : loader,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }

  Widget _buttons(bool isLast) {
    final py = EdgeInsets.symmetric(vertical: 16.h);

    void goLogin() => Get.to(() => LoginScreen());

    void goNext() => _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);

    if (isLast) return AppLabel(AppText.login, expandable: true, padding: py, onTap: goLogin);

    return Row(
      spacing: 16.w,
      children: [
        Expanded(child: AppLabel(AppText.skip, light: true, padding: py, onTap: goLogin)), // Skip btn
        Expanded(child: AppLabel(AppText.continueText, padding: py, onTap: goNext)), // Continue btn
      ],
    );
  }
}
