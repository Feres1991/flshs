import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_logo.dart';
import 'package:my_school/widgets/form/input.dart';
import 'package:my_school/utils/validators.dart' as validators;
import 'package:my_school/screens/auth_screens/otp_screen.dart';

class LogInWithPhoneScreen extends StatefulWidget {
  const LogInWithPhoneScreen({super.key});

  @override
  State<LogInWithPhoneScreen> createState() => _LogInWithPhoneScreenState();
}

class _LogInWithPhoneScreenState extends State<LogInWithPhoneScreen> {
  final authController = Get.find<AuthController>();
  final phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> handleLogin(String otp) async => await authController.loginWithPhone(phoneController.text.trim(), otp);

  Future<void> sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => isLoading = true);
      final res = await ApiService().publicRequest(EndPoints.sendOtp, method: 'POST', body: {'identifier': phoneController.text.trim()});

      Alert.info(AppText.success, res.message ?? AppText.otpSentMessage);

      Get.to(() => OtpScreen(length: res.data['digits'] ?? 4, identifier: phoneController.text.trim(), title: AppText.forgotPasswordTitle, onVerify: handleLogin, onResend: sendOtp));
    } catch (e) {
      Alert.error(AppText.error, (e is ApiError) ? e.message : AppText.somethingWentWrong);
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
              InkWell(onTap: () => Get.back(), child: const Icon(Icons.arrow_back)),
              SizedBox(height: 40.h),
              Center(child: const AppLogo()),
              SizedBox(height: 10.h),
              Center(child: Text(AppText.loginWithPhone, style: AppStyles.bodyText)),
              SizedBox(height: 30.h),
              Container(
                width: 358.w,
                decoration: AppStyles.box(),
                child: Padding(
                  padding: REdgeInsets.all(20).r,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Input(controller: phoneController, type: InputType.phone, prefix: Img.icon(IconPath.phone), hint: AppText.phoneHint, validator: validators.phone()),
                        SizedBox(height: 20.h),
                        InkWell(onTap: sendOtp, child: AppButton(AppText.sendOtp, isLoading: isLoading)),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 180.h),
            ],
          ),
        ),
      ),
    );
  }
}
