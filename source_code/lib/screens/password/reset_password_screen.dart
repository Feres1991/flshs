import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/screens/auth_screens/login_screen.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_logo.dart';
import 'package:my_school/widgets/form/input.dart';
import 'package:my_school/utils/validators.dart' as validators;

class ResetPasswordScreen extends StatefulWidget {
  final String identifier;
  final String otp;

  const ResetPasswordScreen({super.key, required this.identifier, required this.otp});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool isLoading = false;

  Future<void> handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newPassword != confirmPassword) {
      Alert.error(AppText.mismatch, AppText.passwordsNotMatch);
      return;
    }

    try {
      final reqBody = {'identifier': widget.identifier, 'otp': widget.otp, 'new_password': newPassword, 'confirm_password': confirmPassword};

      final res = await ApiService().publicRequest(EndPoints.resetPassword, method: 'POST', body: reqBody);

      Alert.success(AppText.success, res.message ?? AppText.passwordUpdated);

      Get.offAll(() => LoginScreen());
    } catch (e) {
      Alert.error(AppText.failed, (e is ApiError) ? e.message : AppText.failedPasswordUpdate);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              Center(child: Text(AppText.setNewPassword, style: AppStyles.titleText)),
              SizedBox(height: 30.h),
              Container(
                padding: REdgeInsets.all(20).r,
                decoration: AppStyles.box(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Input(controller: newPasswordController, hint: AppText.newPassword, type: InputType.password, validator: validators.password()),
                      Input(controller: confirmPasswordController, hint: AppText.confirmPassword, type: InputType.password, validator: validators.password()),
                      SizedBox(height: 20.h),
                      InkWell(onTap: handleResetPassword, child: AppButton(AppText.resetPassword, isLoading: isLoading))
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
