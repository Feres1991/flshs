import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/screens/profile/edit_profile_screen.dart';
import 'package:my_school/services/translation_service.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_inline_button.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:my_school/widgets/user_avatar.dart';

class ProfileDetailsScreen extends StatelessWidget {
  const ProfileDetailsScreen({super.key});

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text("$label :", style: AppStyles.smallText)),
          Expanded(flex: 5, child: Text(value, style: AppStyles.bodyText)),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final TranslationService translationService = Get.find();
    Get.dialog(
      AlertDialog(
        title: Text(AppText.selectLanguage),
        content: FutureBuilder<List<Map<String, dynamic>>>(
          future: translationService.fetchAvailableLanguages(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError) {
              return Center(child: Text('Failed to load languages'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No languages available'));
            }

            final languages = snapshot.data!;
            return SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final lang = languages[index];
                  return ListTile(
                    title: Text((lang['name'] as String?) ?? 'Unknown'),
                    onTap: () {
                      translationService.loadTranslations(lang['code'] as String?);
                      Get.back(); // Close the dialog
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final String currentLangCode = Get.locale?.languageCode ?? 'fr';

    final List<Map<String, dynamic>> languages = TranslationService.languages.isNotEmpty
        ? TranslationService.languages
        : <Map<String, dynamic>>[
            {'name': 'English', 'code': 'en'},
            {'name': 'Bangla', 'code': 'bn'}
          ];

    final Map<String, dynamic> langMap = languages.firstWhere(
      (lang) => lang['code'] == currentLangCode,
      orElse: () => {'name': 'English', 'code': 'en'},
    );

    final String langName = (langMap['name'] as String?) ?? 'English';

    return Obx(() {
      final user = authController.user;

      if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

      return AppScaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          title: Text(AppText.profile),
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          leadingWidth: 30.w,
          surfaceTintColor: Colors.transparent,
          actions: [
            AppInlineButton(
              text: AppText.edit,
              icon: Img.icon(IconPath.edit, size: 18),
              onTap: () => Get.to(() => const EditProfileScreen()),
            )
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              UserAvatar(imageUrl: user.imageUrl),
              const SizedBox(height: 12),
              Text(user.name ?? "-", style: AppStyles.titleText),
              const SizedBox(height: 4),
              Text(user.type?.label ?? 'N/A', style: AppStyles.bodyText.copyWith(color: Colors.blue)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    infoRow(AppText.name, user.name ?? "-"),
                    infoRow(AppText.email, user.email ?? "-"),
                    infoRow(AppText.mobile, user.mobile ?? "-"),
                    infoRow(AppText.gender, user.gender ?? "-"),
                    infoRow(AppText.religion, user.religion ?? "-"),
                    GestureDetector(
                      onTap: () => _showLanguagePicker(context),
                      child: infoRow(AppText.language, langName),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
