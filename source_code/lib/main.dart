import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/controllers/bottom_nav_controller.dart';
import 'package:my_school/controllers/settings_controller.dart';
import 'package:my_school/features/dashboard/controllers/dashboard_controller.dart';
import 'package:my_school/features/examination/examination_controller.dart';
import 'package:my_school/screens/auth_screens/login_screen.dart';
import 'package:my_school/screens/bottom_nav_screen.dart';
import 'package:my_school/services/translation_service.dart';

final TranslationService translationService = TranslationService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Make status bar transparent
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));

  Get.put(translationService);
  // translationService.loadTranslations(); // 👈 loads saved or default language
  await translationService.loadTranslations(); // loads stored or default
// await translationService.loadTranslations();
// Get.updateLocale(translationService.locale);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 845),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Faculté FLSHS',

          // ✅ Enable GetX translations
          translations: translationService,
          locale: translationService.locale,
          fallbackLocale: const Locale('fr'),

          // theme
          theme: ThemeData(
            textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme.apply()),
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),

          initialBinding: MyAppBindings(),
          home: child,
        );
      },
      child: const InitialScreen(),
    );
  }
}

class MyAppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
    Get.lazyPut(() => BottomNavController());
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => SettingsController());
    // Initialiser le contrôleur d'examen avec le tag 'exam_main'
    Get.put(
      ExaminationController()..setSemestreAndSession(1, 1),
      tag: 'exam_main',
    );
  }
}

// Widget initial qui charge l'utilisateur et navigue directement
class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authController = Get.find<AuthController>();
    try {
      await authController.loadUser(silently: true);
    } catch (e) {
      // Pas de message d'erreur à la première installation
      // L'utilisateur sera simplement redirigé vers l'écran de connexion
    }

    // Navigation immédiate sans délai
    if (mounted) {
      Get.off(() => authController.isLoggedIn
        ? const BottomNavScreen()
        : const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Écran avec le logo de l'application pendant la vérification
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo de l'application
            Image.asset(
              'assets/images/Plan de travail 11.png',
              width: 200.w,
              height: 200.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 30.h),
            // Indicateur de chargement
            SizedBox(
              width: 40.w,
              height: 40.h,
              child: const CircularProgressIndicator(
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

