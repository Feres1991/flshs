import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/models/user.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_button.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:my_school/widgets/form/input.dart';
import 'package:my_school/widgets/user_avatar.dart';
import 'package:my_school/utils/validators.dart' as validators;

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final authController = Get.find<AuthController>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  bool isSaving = false;
  bool isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final user = authController.user!;
    nameController = TextEditingController(text: user.name);
    emailController = TextEditingController(text: user.email);
    phoneController = TextEditingController(text: user.mobile);
  }

  Future<void> _pickAndUploadAvatar() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    try {
      setState(() => isUploadingAvatar = true);

      final res = await ApiService().request(EndPoints.updateAvatar, method: 'POST', body: {"image": File(picked.path)});

      if (!res.success) throw ApiError(res.message ?? AppText.updateFailed);

      authController.user = User.fromJson(res.data); // Update the user object in auth controller with returned data

      setState(() {}); // Refresh avatar UI
      Get.snackbar("Success", res.message ?? "Profile image updated");
    } catch (e) {
      Get.snackbar("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      setState(() => isUploadingAvatar = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => isSaving = true);

      final body = {'name': nameController.text.trim(), 'email': emailController.text.trim(), 'mobile': phoneController.text.trim()};

      final res = await ApiService().request(EndPoints.profileUpdate, method: 'POST', body: body);

      if (!res.success) throw ApiError(res.message ?? AppText.updateFailed);

      authController.user = User.fromJson(res.data); // Update the user with returned data

      Get.snackbar("Success", res.message ?? "Profile updated");

      /// 👇 This ensures it's safe to call after the frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    } catch (e) {
      debugPrint(e.toString());
      Get.snackbar("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = authController.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppScaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        automaticallyImplyLeading: false,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Avatar
                UserAvatar(imageUrl: user.imageUrl, onEdit: _pickAndUploadAvatar),

                const SizedBox(height: 24),

                // Inputs
                Input(label: AppText.name, controller: nameController, validator: validators.required(field: AppText.name)),
                Input(label: AppText.email, controller: emailController, type: InputType.email, validator: validators.email()),
                Input(label: AppText.mobile, controller: phoneController, type: InputType.phone, validator: validators.phone()),

                const SizedBox(height: 24),

                // Save Button
                InkWell(onTap: _saveProfile, child: AppButton(AppText.update, isLoading: isSaving)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
