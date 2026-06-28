import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_logo.dart';

class OtpScreen extends StatefulWidget {
  final int length;
  final String title;
  final String identifier;
  final Future<void> Function(String code) onVerify;
  final VoidCallback? onResend;

  const OtpScreen({super.key, this.length = 4, required this.title, required this.identifier, required this.onVerify, this.onResend});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  late final List<TextEditingController> otpControllers;
  late final List<FocusNode> focusNodes;
  late final List<String> otp;

  Timer? timer;
  int seconds = 59;
  bool isVerifying = false;

  @override
  void initState() {
    super.initState();
    otpControllers = List.generate(widget.length, (_) => TextEditingController());
    focusNodes = List.generate(widget.length, (_) => FocusNode());
    otp = List.generate(widget.length, (_) => "");
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    seconds = 59;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      (seconds > 0) ? setState(() => seconds--) : t.cancel();
    });
  }

  @override
  void dispose() {
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var n in focusNodes) {
      n.dispose();
    }
    timer?.cancel();
    super.dispose();
  }

  void verifyOtp() async {
    try {
      setState(() => isVerifying = true);
      await widget.onVerify(otp.join());
    } catch (e) {
      verifyField();
      Alert.error(AppText.error, (e is ApiError) ? e.message : AppText.tryAgain);
    } finally {
      setState(() => isVerifying = false);
    }
  }

  void verifyField() async {
    for (var c in otpControllers) {
      c.clear();
    }
    otp.fillRange(0, widget.length, "");
    focusNodes.first.requestFocus();
  }

  Widget buildOtpFields() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSpacing = 10.w * (widget.length - 1);
        final boxSize = (constraints.maxWidth - totalSpacing) / widget.length;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.length, (index) {
            return Padding(
              padding: EdgeInsets.only(right: index != widget.length - 1 ? 10.w : 0),
              child: Container(
                width: boxSize,
                height: boxSize,
                decoration: AppStyles.box(),
                alignment: Alignment.center,
                child: Center(
                  child: TextField(
                    autofocus: index == 0,
                    controller: otpControllers[index],
                    focusNode: focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: TextStyle(fontSize: (boxSize * 0.6).sp, height: 1),
                    strutStyle: const StrutStyle(forceStrutHeight: true, height: 1, leading: 0),
                    decoration: const InputDecoration(counterText: '', border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                    onChanged: (value) {
                      otp[index] = value;
                      if (value.isNotEmpty) {
                        if (index < widget.length - 1) {
                          FocusScope.of(context).requestFocus(focusNodes[index + 1]); // Move forward if character entered
                        } else {
                          FocusScope.of(context).unfocus(); // Optional: auto-close keyboard at end
                        }
                      } else if (value.isEmpty && index > 0) {
                        FocusScope.of(context).requestFocus(focusNodes[index - 1]); // Move backward on backspace
                      }
                    },
                    onSubmitted: (_) {
                      if (index == widget.length - 1) verifyOtp();
                    },
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String timerText = AppText.resendCodeTimer.replaceAll(":seconds", seconds.toString());
    String otpSentMessage = AppText.otpSentMessage.replaceAll(":identifier", widget.identifier);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    SizedBox(height: 24.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(onTap: () => Get.back(), child: const Icon(Icons.arrow_back)),
                    ),
                    SizedBox(height: 24.h),
                    Center(child:  AppLogo()),
                    SizedBox(height: 12.h),
                    Text(widget.title, style: AppStyles.titleText, textAlign: TextAlign.center),
                    SizedBox(height: 6.h),
                    Text(otpSentMessage, style: AppStyles.smallText, textAlign: TextAlign.center),
                    SizedBox(height: 30.h),
                    Container(
                      padding: REdgeInsets.all(20).r,
                      decoration: AppStyles.box(),
                      child: Column(
                        children: [
                          buildOtpFields(),
                          SizedBox(height: 30.h),
                          InkWell(onTap: verifyOtp, child: AppButton(AppText.verify, isLoading: isVerifying)),
                          SizedBox(height: 16.h),
                          Text(timerText, style: AppStyles.smallText.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Bottom resend section
            Padding(
              padding: EdgeInsets.only(bottom: 24.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppText.codeNotReceived, style: AppStyles.smallText),
                  TextButton(
                    onPressed: seconds > 0
                        ? null
                        : () {
                            widget.onResend?.call();
                            startTimer();
                          },
                    child: Text(
                      AppText.resendCode,
                      style: AppStyles.font(color: seconds > 0 ? Colors.grey : AppColors.primary, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
