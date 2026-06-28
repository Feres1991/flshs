import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/models/annee_universitaire_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/validators.dart' as validators;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final authController = Get.find<AuthController>();
  final apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // Variables pour les années universitaires
  List<AnneeUniversitaireModel> anneeList = [];
  AnneeUniversitaireModel? selectedAnnee;
  bool isLoadingAnnees = true;

  @override
  void initState() {
    super.initState();
    _loadAnneeUniversitaire();
  }

  Future<void> _loadAnneeUniversitaire() async {
    try {
      setState(() => isLoadingAnnees = true);

      final response = await apiService.getAnneeUniversitaire();

      if (response.success) {
        final anneeResponse = AnneeUniversitaireResponse.fromJson(response.data);

        setState(() {
          anneeList = anneeResponse.listAnnee;
          // Sélectionner automatiquement l'année courante
          // On trouve l'objet dans listAnnee qui correspond à currentAnnee
          if (anneeResponse.currentAnnee.isNotEmpty) {
            final currentAnneeValue = anneeResponse.currentAnnee.first.value;
            selectedAnnee = anneeList.firstWhereOrNull((annee) => annee.value == currentAnneeValue);
          }
          isLoadingAnnees = false;
        });
      }
    } catch (e) {
      print('❌ Erreur lors du chargement des années: $e');
      setState(() => isLoadingAnnees = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedAnnee == null) {
      Get.snackbar(
        'Erreur',
        'Veuillez sélectionner une année universitaire',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    print('🔘 Bouton Login cliqué');
    print('📧 Email: ${emailController.text.trim()}');
    print('📅 Année universitaire: ${selectedAnnee!.label} (ID: ${selectedAnnee!.value})');

    await authController.login(
      emailController.text.trim(),
      passwordController.text.trim(),
      selectedAnnee!.value, // Passer l'ID de l'année sélectionnée
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            /// Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 60.h),
                    // Logo image
                    Center(
                      child: Image.asset(
                        'assets/images/facSfax.png',
                        height: 120.h,
                        width: 120.w,
                      ),
                    ),
                    SizedBox(height: 50.h),
                    // Form fields without container
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: TextFormField(
                              controller: emailController,
                              decoration: InputDecoration(
                                hintText: "Adresse E-mail",
                                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                                prefixIcon: Icon(Icons.email_outlined, color: Colors.blue, size: 20.sp),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer votre email';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 16.h),
                          // Password field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: TextFormField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: "Mot de passe",
                                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                                prefixIcon: Icon(Icons.lock_outline, color: Colors.blue, size: 20.sp),
                                suffixIcon: Icon(Icons.visibility_off_outlined, color: Colors.grey[400], size: 20.sp),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                              ),
                              validator: validators.password(),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Academic year dropdown
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: isLoadingAnnees
                                ? Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          height: 20.h,
                                          width: 20.w,
                                          child: const CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                        SizedBox(width: 12.w),
                                        Text(
                                          'Chargement des années...',
                                          style: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                                        ),
                                      ],
                                    ),
                                  )
                                : DropdownButtonFormField<AnneeUniversitaireModel>(
                                    value: selectedAnnee,
                                    decoration: InputDecoration(
                                      hintText: "Année universitaire",
                                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                                    ),
                                    dropdownColor: Colors.white,
                                    icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                                    isExpanded: true,
                                    items: anneeList.map((annee) {
                                      return DropdownMenuItem<AnneeUniversitaireModel>(
                                        value: annee,
                                        child: Text(
                                          annee.label,
                                          style: TextStyle(fontSize: 14.sp, color: Colors.black87),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (AnneeUniversitaireModel? newValue) {
                                      setState(() {
                                        selectedAnnee = newValue;
                                      });
                                      print('📅 Année sélectionnée: ${newValue?.label}');
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Veuillez sélectionner une année universitaire';
                                      }
                                      return null;
                                    },
                                  ),
                          ),
                          SizedBox(height: 30.h),
                          // Login button
                          Obx(() => InkWell(
                            onTap: authController.isLoading ? null : handleLogin,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4DB6AC), // Teal color
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: authController.isLoading
                                    ? SizedBox(
                                        height: 20.h,
                                        width: 20.w,
                                        child: const CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Se connecter',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          )),

                          SizedBox(height: 40.h),
                          // Image Plan de travail 11 en bas
                          Center(
                            child: Image.asset(
                              'assets/images/Plan de travail 11.png',
                              height: 180.h,
                              width: 300.w,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            /// Fixed bottom phone login link
            /*Padding(
              padding: REdgeInsets.only(bottom: 24).r,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Img.icon(IconPath.phone),
                  SizedBox(width: 6.w),
                  InkWell(
                    onTap: () => Get.to(() => const LogInWithPhoneScreen()),
                    child: Text(AppText.loginWithPhone, style: AppStyles.font(color: AppColors.primary, size: 16.sp)),
                  ),
                ],
              ),
            ),*/
          ],
        ),
      ),
    );
  }
}
