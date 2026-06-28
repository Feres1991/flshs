import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:my_school/models/user.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

/// Service pour récupérer l' emploi du temps depuis l'API
class EmploiDuTempsService {
  /// Récupère l' emploi du temps (PDF) via GET /impression_group_shedule_etudiant/{etudiant_id}/{semestre_id}/{annee_id}
  ///
  /// Pas de body, utilise les paramètres dans l'URL
  Future<Uint8List?> getEmploiDuTemps({
    required int etudiantId,
    required int semestreId,
    required int anneeId,
  }) async {
    try {
      final url = EndPoints.resultatsPDF(etudiantId, semestreId, anneeId);

      print('📅 Récupération de l\' emploi du temps depuis: $url');
      print('   - Étudiant ID: $etudiantId');
      print('   - Semestre: $semestreId');
      print('   - Année ID: $anneeId');

      final token = await AppStorage.getAccessToken();

      final headers = {
        'Accept': 'image/png, image/jpeg, image/jpg, application/pdf, application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Status code: ${response.statusCode}');
      print('📥 Content-Type: ${response.headers['content-type']}');

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'];
        if (contentType != null &&
            (contentType.contains('image') || contentType.contains('pdf'))) {
          print('✅ Fichier récupéré avec succès (${response.bodyBytes.length} bytes) - Type: $contentType');
          return response.bodyBytes;
        } else {
          // Réponse JSON (ex: file does not exist) → pas d'erreur, juste null
          print('⚠️ Pas de fichier disponible: ${response.body}');
          return null;
        }
      } else {
        // Toute erreur HTTP (404, 500...) → pas d'erreur affichée, juste null
        print('⚠️ Emploi du temps non disponible (${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Erreur lors de la récupération de l\' emploi du temps: $e');
      Alert.error(AppText.failed, (e is ApiError) ? e.message : 'Erreur de connexion');
      return null;
    }
  }

  /// Récupère l' emploi du temps pour l'utilisateur connecté et un semestre donné
  Future<Uint8List?> getEmploiDuTempsBySemestre({
    required int semestreId,
  }) async {
    try {
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        Alert.error(AppText.failed, 'Utilisateur non connecté');
        return null;
      }

      final userData = jsonDecode(userJson);
      final user = User.fromJson(userData);

      // Récupérer l'étudiant ID
      final etudiantId = user.idEtudiant ?? user.id;

      // Récupérer l'année universitaire
      final anneeId = prefs.getInt('annee_id') ?? user.anneeId ?? EndPoints.anneeId;

      print('👤 Récupération de l\' emploi du temps pour:');
      print('   - Étudiant ID: $etudiantId');
      print('   - Semestre: $semestreId');
      print('   - Année ID: $anneeId');

      if (etudiantId == null) {
        Alert.error(AppText.failed, 'ID étudiant introuvable');
        return null;
      }

      return await getEmploiDuTemps(
        etudiantId: etudiantId,
        semestreId: semestreId,
        anneeId: anneeId is int ? anneeId : int.parse(anneeId.toString()),
      );
    } catch (e) {
      print('❌ Erreur: $e');
      Alert.error(AppText.failed, 'Impossible de récupérer vos informations');
      return null;
    }
  }
}
