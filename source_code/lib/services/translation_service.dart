import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/services/app_storage.dart';

class TranslationService extends Translations {
  final Rx<Locale> _locale = const Locale('fr').obs;

  static const _languageKey = 'selected_language';

  // Liste des langues disponibles
  static List<Map<String, dynamic>> languages = [
    {'name': 'English', 'code': 'en'},
    {'name': 'Français', 'code': 'fr'},
    {'name': 'العربية', 'code': 'ar'},
  ];

  Locale get locale => _locale.value;

  // ✅ Traductions locales (pas d'appel API)
  @override
  Map<String, Map<String, String>> get keys => {
    'en': _englishTranslations,
    'fr': _frenchTranslations,
    'ar': _arabicTranslations,
  };


  /// 🔄 Charger la langue sauvegardée (sans appel API)
  Future<void> loadTranslations([String? languageCode]) async {
    try {
      final savedLanguage = await getLanguage();
      final localeCode = languageCode ?? savedLanguage ?? 'fr';

      _locale.value = Locale(localeCode);
      await saveLanguage(localeCode);
      Get.updateLocale(_locale.value);

      print('✅ Langue chargée: $localeCode');
    } catch (e) {
      print('❌ Erreur chargement langue: $e');
      _locale.value = const Locale('fr');
      Get.updateLocale(_locale.value);
    }
  }

  /// 🌐 Changer la langue
  Future<void> changeLanguage(String languageCode) async {
    await saveLanguage(languageCode);
    _locale.value = Locale(languageCode);
    Get.updateLocale(_locale.value);
  }

  /// 📋 Récupérer la liste des langues disponibles (sans appel API)
  Future<List<Map<String, dynamic>>> fetchAvailableLanguages() async {
    // Retourne simplement la liste locale des langues
    return Future.value(languages);
  }

  /// 🧩 Traduire une clé avec fallback
  static String trf(String key) {
    final locale = Get.locale?.languageCode ?? 'fr';
    final allKeys = Get.translations[locale] ?? {};

    if (allKeys.containsKey(key)) return key.tr;

    // Fallback: retourner la clé si la traduction n'existe pas
    return key;
  }

  /// 🗂️ Gestion des préférences de langue
  static Future<void> saveLanguage(String lang) async {
    final prefs = await AppStorage.sharedPrefs;
    await prefs.setString(_languageKey, lang);
  }

  static Future<String?> getLanguage() async {
    final prefs = await AppStorage.sharedPrefs;
    return prefs.getString(_languageKey);
  }

  // 📚 Traductions anglaises
  static const Map<String, String> _englishTranslations = {
    'app_title': 'My School',
    'home': 'Home',
    'profile': 'Profile',
    'schedule': 'Schedule',
    'class_routine': 'Class Routine',
    'notes': 'Notes',
    'settings': 'Settings',
    'logout': 'Logout',
    'welcome': 'Welcome',
    'loading': 'Loading...',
    'login': 'Login',
    'email': 'Email',
    'password': 'Password',
    'remember_me': 'Remember me',
    'forgot_password': 'Forgot password?',
    'success': 'Success',
    'error': 'Error',
    'failed': 'Failed',
    'submit': 'Submit',
    'cancel': 'Cancel',
    'save': 'Save',
    'delete': 'Delete',
    'edit': 'Edit',
    'search': 'Search',
    'no_data': 'No data available',
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };

  // 📚 Traductions françaises
  static const Map<String, String> _frenchTranslations = {
    'app_title': 'Mon École',
    'home': 'Accueil',
    'profile': 'Profil',
    'schedule': 'Emploi du temps',
    'class_routine': 'Calendrier',
    'notes': 'Notes',
    'settings': 'Paramètres',
    'logout': 'Déconnexion',
    'welcome': 'Bienvenue',
    'loading': 'Chargement...',
    'login': 'Connexion',
    'email': 'Email',
    'password': 'Mot de passe',
    'remember_me': 'Se souvenir de moi',
    'forgot_password': 'Mot de passe oublié?',
    'success': 'Succès',
    'error': 'Erreur',
    'failed': 'Échec',
    'submit': 'Soumettre',
    'cancel': 'Annuler',
    'save': 'Enregistrer',
    'delete': 'Supprimer',
    'edit': 'Modifier',
    'search': 'Rechercher',
    'no_data': 'Aucune donnée disponible',
    'monday': 'Lundi',
    'tuesday': 'Mardi',
    'wednesday': 'Mercredi',
    'thursday': 'Jeudi',
    'friday': 'Vendredi',
    'saturday': 'Samedi',
    'sunday': 'Dimanche',
  };

  // 📚 Traductions arabes
  static const Map<String, String> _arabicTranslations = {
    'app_title': 'مدرستي',
    'home': 'الرئيسية',
    'profile': 'الملف الشخصي',
    'schedule': 'الجدول الزمني',
    'class_routine': 'البرنامج',
    'notes': 'الملاحظات',
    'settings': 'الإعدادات',
    'logout': 'تسجيل الخروج',
    'welcome': 'مرحبا',
    'loading': 'جاري التحميل...',
    'login': 'تسجيل الدخول',
    'email': 'البريد الإلكتروني',
    'password': 'كلمة المرور',
    'remember_me': 'تذكرني',
    'forgot_password': 'نسيت كلمة المرور؟',
    'success': 'نجح',
    'error': 'خطأ',
    'failed': 'فشل',
    'submit': 'إرسال',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'delete': 'حذف',
    'edit': 'تعديل',
    'search': 'بحث',
    'no_data': 'لا توجد بيانات',
    'monday': 'الإثنين',
    'tuesday': 'الثلاثاء',
    'wednesday': 'الأربعاء',
    'thursday': 'الخميس',
    'friday': 'الجمعة',
    'saturday': 'السبت',
    'sunday': 'الأحد',
  };
}
