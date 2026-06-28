import 'dart:convert';
import 'package:my_school/models/demande.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_response.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/services/app_storage.dart';

class DemandeService {
  /// Récupérer la liste des demandes de l'étudiant
  Future<List<Demande>> getDemandesList() async {
    try {
      print('📋 Récupération de la liste des demandes...');

      // Récupérer l'ID de l'étudiant depuis les données locales
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        print('❌ Données utilisateur non trouvées');
        return [];
      }

      final userData = jsonDecode(userJson);
      final etudiantId = userData['id_etudiant'] ?? userData['id'];

      print('👤 ID Étudiant: $etudiantId');

      final response = await ApiService().request(
        EndPoints.demandesList,
        method: 'POST',
        body: {
          'id': etudiantId,
        },
      );

      if (response.success && response.data != null) {
        final List<dynamic> demandesJson = response.data['Demandes'] ?? [];
        final demandes = demandesJson
            .map((json) => Demande.fromJson(json))
            .toList();

        print('✅ ${demandes.length} demande(s) récupérée(s)');
        return demandes;
      }

      print('⚠️ Aucune demande trouvée');
      return [];
    } catch (e) {
      print('❌ Erreur lors de la récupération des demandes: $e');
      rethrow;
    }
  }

  /// Créer une nouvelle demande
  Future<ApiResponse> createDemande({
    required String raison,
    required String langue,
  }) async {
    try {
      print('📝 Création d\'une nouvelle demande');

      // Récupérer l'ID de l'étudiant depuis les données locales
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        print('❌ Données utilisateur non trouvées');
        throw Exception('Utilisateur non connecté');
      }

      final userData = jsonDecode(userJson);
      final etudiantId = userData['id_etudiant'] ?? userData['id'];
      final anneeId = userData['annee_id'] ?? 4;

      // Obtenir l'année actuelle
      final currentYear = DateTime.now().year;

      print('👤 ID Étudiant: $etudiantId');
      print('📅 Année ID: $anneeId');
      print('📅 Année: $currentYear');
      print('📋 Raison: $raison');
      print('🌐 Langue: $langue');

      final response = await ApiService().request(
        EndPoints.demandesCreate,
        method: 'POST',
        body: {
          'id': etudiantId,
          'annee_id': anneeId,
          'annee': currentYear.toString(),
          'attestation_id': 1, // ID fixe pour "Attestation de Présence"
          'raison': raison,
          'langue': langue,
        },
      );

      return response;
    } catch (e) {
      print('❌ Erreur lors de la création de la demande: $e');
      rethrow;
    }
  }

  /// Annuler une demande
  Future<ApiResponse> cancelDemande(int demandeId) async {
    try {
      print('🗑️ Annulation de la demande #$demandeId');

      final response = await ApiService().request(
        '${EndPoints.demandesCancel}/$demandeId',
        method: 'DELETE',
      );

      return response;
    } catch (e) {
      print('❌ Erreur lors de l\'annulation de la demande: $e');
      rethrow;
    }
  }
}

