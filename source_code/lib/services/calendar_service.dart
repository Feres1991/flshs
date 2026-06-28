import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

/// Service pour récupérer le calendrier (image) depuis l'API
class CalendarService {
  /// Récupère l'image du calendrier pour un étudiant
  ///
  /// [studentId] - ID de l'étudiant (ex: 6681)
  /// [niveauId] - ID du niveau (ex: 1)
  /// [anneeId] - ID de l'année (ex: 4)
  ///
  /// Retourne les bytes de l'image
  Future<Uint8List?> getCalendarImage({
    required int studentId,
    required int niveauId,
    int? anneeId,
  }) async {
    try {
      // Utiliser l'anneeId depuis EndPoints si non fourni
      final year = anneeId ?? EndPoints.anneeId;

      final url = '${EndPoints.baseUrl}/impression_group_shedule_etudiant/$studentId/$niveauId/$year';

      print('📅 Récupération du calendrier depuis: $url');

      // Récupérer le token pour l'authentification
      final token = await AppStorage.getAccessToken();

      final headers = {
        'Accept': 'image/png, image/jpeg, image/jpg, application/pdf, application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      // Faire la requête HTTP
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Status code: ${response.statusCode}');
      print('📥 Content-Type: ${response.headers['content-type']}');

      if (response.statusCode == 200) {
        // Vérifier que c'est bien une image ou un PDF
        final contentType = response.headers['content-type'];
        if (contentType != null && (contentType.contains('image') || contentType.contains('pdf'))) {
          print('✅ Fichier récupéré avec succès (${response.bodyBytes.length} bytes) - Type: $contentType');
          return response.bodyBytes;
        } else {
          print('⚠️ La réponse n\'est ni une image ni un PDF: $contentType');
          Alert.error(AppText.failed, 'Format de réponse invalide');
          return null;
        }
      } else {
        print('❌ Erreur ${response.statusCode}: ${response.body}');
        Alert.error(AppText.failed, 'Impossible de récupérer le calendrier (Code: ${response.statusCode})');
        return null;
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération du calendrier: $e');
      Alert.error(AppText.failed, (e is ApiError) ? e.message : 'Erreur de connexion');
      return null;
    }
  }

  /// Récupère le calendrier pour l'utilisateur connecté
  Future<Uint8List?> getMyCalendar() async {
    try {
      // Récupérer les infos de l'utilisateur connecté
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        Alert.error(AppText.failed, 'Utilisateur non connecté');
        return null;
      }

      final userData = jsonDecode(userJson);
      final studentId = userData['id_etudiant'] ?? userData['id'];
      final niveauId = userData['niveau_id'] ?? 1;
      final anneeId = userData['annee_id'] ?? EndPoints.anneeId;

      print('👤 Récupération du calendrier pour:');
      print('   - Student ID: $studentId');
      print('   - Niveau ID: $niveauId');
      print('   - Année ID: $anneeId');

      return await getCalendarImage(
        studentId: studentId,
        niveauId: niveauId,
        anneeId: anneeId,
      );
    } catch (e) {
      print('❌ Erreur: $e');
      Alert.error(AppText.failed, 'Impossible de récupérer vos informations');
      return null;
    }
  }
}

