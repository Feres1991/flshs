import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_response.dart';

/// Exemple de service pour interagir avec d'autres endpoints de votre API
///
/// Ce fichier montre comment créer des requêtes authentifiées vers votre backend.
/// Le token JWT est automatiquement ajouté par ApiService.
class ExampleBackendService {

  /// Exemple 1 : Récupérer les informations du profil étudiant
  ///
  /// GET /api/student/profile
  Future<ApiResponse> getStudentProfile() async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/profile',
        method: 'GET',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 2 : Récupérer les notes de l'étudiant
  ///
  /// GET /api/student/grades
  Future<ApiResponse> getStudentGrades({int? semesterId}) async {
    try {
      String url = 'https://flshs.scolarite.backcresus-institut.ovh/api/student/grades';

      if (semesterId != null) {
        url += '?semester_id=$semesterId';
      }

      final response = await ApiService().request(
        url,
        method: 'GET',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 3 : Récupérer l'emploi du temps
  ///
  /// GET /api/student/schedule
  Future<ApiResponse> getSchedule() async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/schedule',
        method: 'GET',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 4 : Récupérer les absences
  ///
  /// GET /api/student/absences
  Future<ApiResponse> getAbsences({String? startDate, String? endDate}) async {
    try {
      String url = 'https://flshs.scolarite.backcresus-institut.ovh/api/student/absences';

      List<String> params = [];
      if (startDate != null) params.add('start_date=$startDate');
      if (endDate != null) params.add('end_date=$endDate');

      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      final response = await ApiService().request(
        url,
        method: 'GET',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 5 : Soumettre un devoir (avec fichier)
  ///
  /// POST /api/student/homework/submit
  Future<ApiResponse> submitHomework({
    required int homeworkId,
    required String filePath,
    String? comment,
  }) async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/homework/submit',
        method: 'POST',
        body: {
          'homework_id': homeworkId,
          'file': filePath, // Le fichier sera automatiquement géré par ApiService
          if (comment != null) 'comment': comment,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 6 : Mettre à jour le profil
  ///
  /// PUT /api/student/profile/update
  Future<ApiResponse> updateProfile({
    String? phone,
    String? address,
    String? emergencyContact,
  }) async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/profile/update',
        method: 'PUT',
        body: {
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (emergencyContact != null) 'emergency_contact': emergencyContact,
        },
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 7 : Récupérer les notifications
  ///
  /// GET /api/student/notifications
  Future<ApiResponse> getNotifications({int page = 1, int perPage = 20}) async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/notifications?page=$page&per_page=$perPage',
        method: 'GET',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Exemple 8 : Marquer une notification comme lue
  ///
  /// POST /api/student/notifications/{id}/read
  Future<ApiResponse> markNotificationAsRead(int notificationId) async {
    try {
      final response = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/notifications/$notificationId/read',
        method: 'POST',
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}

/// Utilisation dans un Controller GetX
///
/// ```dart
/// class StudentController extends GetxController {
///   final ExampleBackendService _service = ExampleBackendService();
///
///   Future<void> loadProfile() async {
///     try {
///       final response = await _service.getStudentProfile();
///
///       if (response.success) {
///         final userData = response.data['user'];
///         // Traiter les données...
///       }
///     } catch (e) {
///       print('Erreur: $e');
///     }
///   }
/// }
/// ```
///
/// Notes importantes :
/// - Tous ces appels incluent automatiquement le token JWT
/// - Le format de réponse {"status": 200, "errNum": "200", "msg": "ok"} est géré automatiquement
/// - En cas d'erreur 401 (token expiré), ApiService tentera de rafraîchir le token automatiquement
/// - Vous pouvez accéder aux données via response.data
/// - Vérifiez toujours response.success avant d'accéder aux données

