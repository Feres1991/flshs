import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:my_school/models/settings_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/api_response.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  final Rx<AppSettings?> _appSettings = Rx<AppSettings?>(null);

  AppSettings? get settings => _appSettings.value;
  set settings(AppSettings? value) => _appSettings.value = value;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final settingsJson = await AppStorage.getAppSettings();
    try {
      settings = AppSettings.fromJson(json.decode(settingsJson!));
    } catch (_) {
      if (kDebugMode) debugPrint("Settings corrupted JSON or null");
    } finally {
      fetchSettings(); // update from server
    }
  }

  Future<void> fetchSettings() async {
    try {
      // ⚠️ API /app/settings n'existe pas dans le backend
      // Utilisation de paramètres par défaut pour éviter les erreurs
      print('⚠️ API /app/settings non disponible - Utilisation de paramètres par défaut');

      // Créer un objet avec des valeurs par défaut
      settings = AppSettings.fromJson({
        'app_name': 'My School',
        'app_logo': '',
        'primary_color': '#007AFF',
        'secondary_color': '#5856D6',
        'app_version': '1.0.0',
        'maintenance_mode': false,
        'force_update': false,
      });

      await AppStorage.saveAppSettings(json.encode(settings!.toJson()));

      // Option : commenter l'appel API qui échoue
      // final ApiResponse res = await ApiService().publicRequest(EndPoints.appSettings);
      // settings = AppSettings.fromJson(res.data);
      // await AppStorage.saveAppSettings(json.encode(settings!.toJson()));

    } catch (e) {
      print('❌ Erreur settings: $e');
      // Ne pas afficher d'alerte pour éviter de perturber l'utilisateur
      // Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }
}
