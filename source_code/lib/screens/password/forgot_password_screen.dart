import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/screens/auth_screens/otp_screen.dart';
import 'package:my_school/screens/password/reset_password_screen.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/validators.dart' as validators;
import 'package:my_school/utils/strings.dart'; // Assuming AppText is here
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_logo.dart';
import 'package:my_school/widgets/form/input.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final inputController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  Future<void> onVerify(String otp) async {
    final identifier = inputController.text.trim();
    await ApiService().publicRequest(EndPoints.verifyOtp, method: 'POST', body: {'identifier': identifier, 'otp': otp});
    Get.to(() => ResetPasswordScreen(identifier: identifier, otp: otp));
  }

  Future<void> handleSendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      final res = await ApiService().publicRequest(EndPoints.sendOtp, method: 'POST', body: {'identifier': inputController.text.trim()});

      if (!res.success) throw ApiError(res.message ?? 'Failed to send OTP');
      Alert.info(AppText.success, res.message ?? '');

      Get.to(() => OtpScreen(length: res.data['digits'] ?? 4, identifier: inputController.text.trim(), title: AppText.forgotPasswordTitle, onVerify: onVerify, onResend: handleSendOtp));
    } catch (e) {
      Alert.error(AppText.error, (e is ApiError) ? e.message : AppText.somethingWentWrong);
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.h),
              InkWell(onTap: () => Get.back(), child: Icon(Icons.arrow_back, size: 24.sp)),
              SizedBox(height: 40.h),
              Center(child:  AppLogo()),
              SizedBox(height: 20.h),
              Center(child: Text(AppText.forgotPasswordTitle, style: AppStyles.titleText)),
              SizedBox(height: 8.h),
              Center(child: Text(AppText.forgotPasswordSubtitle, style: AppStyles.smallText, textAlign: TextAlign.center)),
              SizedBox(height: 30.h),
              Container(
                padding: REdgeInsets.all(20).r,
                decoration: AppStyles.box(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Input(controller: inputController, hint: AppText.emailHint, type: InputType.email, prefix: Img.icon(IconPath.envelope), validator: validators.email()),
                      SizedBox(height: 30.h),
                      InkWell(onTap: handleSendOtp, child: AppButton(AppText.sendOtp, isLoading: isLoading)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
