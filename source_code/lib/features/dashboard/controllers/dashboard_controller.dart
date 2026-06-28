import 'package:get/get.dart';
import 'package:my_school/features/dashboard/models/dashboard_summary.dart';

class DashboardController extends GetxController {
  final summary = Rx<DashboardSummary?>(null);
  var isLoading = true.obs;

  @override
  void onInit() {
    // Désactivé : les statistiques du dashboard ne sont pas affichées
    // fetchDashboardSummary();
    super.onInit();
  }

  /// 📰 Get Dashboard Summary
  void fetchDashboardSummary() async {
    try {
      isLoading(true);

      // ⚠️ API /student/dashboard n'existe pas dans le backend
      // Utilisation de données par défaut pour éviter les erreurs
      print('⚠️ API /student/dashboard non disponible - Utilisation de données par défaut');

      // Créer un objet vide ou avec des valeurs par défaut
      summary.value = DashboardSummary.fromJson({
        'total_students': 0,
        'total_teachers': 0,
        'total_subjects': 0,
        'total_classes': 0,
        'pending_homework': 0,
        'upcoming_exams': 0,
        'notices': 0,
        'attendance_percentage': 0,
      });

      // Option : commenter l'appel API qui échoue
      // final response = await _apiService.request(EndPoints.dashboard);
      // summary.value = DashboardSummary.fromJson(response.data['summary']);

    } catch (e) {
      print('❌ Erreur dashboard: $e');
      // Ne pas afficher d'alerte pour éviter de perturber l'utilisateur
      // Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      isLoading(false);
    }
  }
}
