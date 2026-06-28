import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/utils/validators.dart' as validators;
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_logo.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:my_school/widgets/form/input.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> handleChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      final body = {
        'current_password': currentPasswordController.text,
        'new_password': newPasswordController.text,
        'new_password_confirmation': confirmPasswordController.text,
      };

      await ApiService().request(EndPoints.changePassword, method: 'POST', body: body);

      Get.back();

      Alert.success(AppText.success, AppText.passwordChangedSuccessfully);
    } catch (e) {
      Alert.error(AppText.error, (e is ApiError) ? e.message : AppText.somethingWentWrong);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40.h),
              Center(child: AppLogo()),
              SizedBox(height: 20.h),
              Center(child: Text(AppText.changePasswordTitle, style: AppStyles.titleText)),
              SizedBox(height: 8.h),
              Center(child: Text(AppText.changePasswordSubtitle, style: AppStyles.smallText, textAlign: TextAlign.center)),
              SizedBox(height: 30.h),
              Container(
                padding: REdgeInsets.all(20).r,
                decoration: AppStyles.box(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Input(controller: currentPasswordController, type: InputType.password, hint: AppText.currentPassword, prefix: Img.icon(IconPath.lock), validator: validators.password()),
                      SizedBox(height: 20.h),
                      Input(controller: newPasswordController, type: InputType.password, hint: AppText.newPassword, prefix: Img.icon(IconPath.lock), validator: validators.password()),
                      SizedBox(height: 20.h),
                      Input(
                        controller: confirmPasswordController,
                        type: InputType.password,
                        hint: AppText.confirmPassword,
                        prefix: Img.icon(IconPath.lock),
                        validator: (val) => val != newPasswordController.text ? AppText.passwordMismatch : null,
                      ),
                      SizedBox(height: 30.h),
                      InkWell(onTap: handleChangePassword, child: AppButton(AppText.changePasswordButton, isLoading: isLoading)),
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
