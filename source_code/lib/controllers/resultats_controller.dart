import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/end_points.dart';

class ResultatsController extends GetxController {
  final int? semestreId;
  final int? sessionId;

  ResultatsController({this.semestreId, this.sessionId});

  final RxBool isLoading = false.obs;
  final RxString pdfUrl = ''.obs;
  final Rx<Uint8List?> pdfBytes = Rx<Uint8List?>(null);
  final RxString infoMessage = ''.obs; // message simple (sans erreur)

  // Track les changements de paramètres pour forcer le refresh du UI
  final RxString _refreshTrigger = 'semestre_1_session_1'.obs;
  String get refreshTrigger => _refreshTrigger.value;

  @override
  void onInit() {
    super.onInit();
    loadResultats();
  }

  /// Recharge les données avec de nouveaux paramètres
  Future<void> reload(int? semestre, int? session) async {
    print('🔄 ========== RELOAD RESULTATS CONTROLLER ==========');
    print('   - Ancien semestre: $semestreId, session: $sessionId');
    print('   - Nouveau semestre: $semestre, session: $session');

    // Utiliser une approche pour mettre à jour les paramètres
    // On crée une nouvelle instance du contrôleur via Get.put
    final tag = 'resultats_${semestre}_${session ?? 1}';
    if (Get.isRegistered<ResultatsController>(tag: tag)) {
      final controller = Get.find<ResultatsController>(tag: tag);
      await controller.loadResultats();
    }
    print('🔄 ========== FIN RELOAD RESULTATS CONTROLLER ==========');
  }

  Future<void> loadResultats() async {
    try {
      isLoading.value = true;
      pdfBytes.value = null;
      infoMessage.value = '';

      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        // Utilisateur pas encore connecté, on sort silencieusement
        isLoading.value = false;
        return;
      }

      final userData = jsonDecode(userJson);
      final cin = userData['cin']?.toString();
      final anneeId = prefs.getInt('annee_id') ?? userData['annee_id'] ?? EndPoints.anneeId;

      // Déterminer le label du semestre/session
      String semestreLabel;
      if (sessionId == 2) {
        // Contrôle
        semestreLabel = 'Contrôle';
      } else if (semestreId == 2) {
        // Semestre 2
        semestreLabel = 'Semestre 2';
      } else {
        // Semestre 1 (défaut)
        semestreLabel = 'Semestre 1';
      }

      print('📊 Chargement des résultats...');
      print('   - CIN: $cin');
      print('   - Semestre/Session: $semestreLabel');
      print('   - Année ID: $anneeId');

      if (cin == null || cin.isEmpty) {
        Alert.error('Erreur', 'CIN étudiant introuvable');
        return;
      }

      final url = '${EndPoints.baseUrl}/resultat/download';
      final token = await AppStorage.getAccessToken();

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/pdf, image/png, image/jpeg, application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'annee_id': anneeId is int ? anneeId : int.parse(anneeId.toString()),
          'cin': cin,
          'semestre_id': semestreLabel,
        }),
      );

      print('📥 Status: ${response.statusCode}');
      print('📥 Content-Type: ${response.headers['content-type']}');

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'] ?? '';
        if (contentType.contains('pdf') || contentType.contains('image')) {
          pdfBytes.value = response.bodyBytes;
          pdfUrl.value = url;
          print('✅ PDF reçu (${response.bodyBytes.length} bytes)');
        } else {
          // Vérifier si c'est un JSON avec "file does not exist"
          print('⚠️ Réponse inattendue: $contentType');
          print('📄 Body: ${response.body}');
          try {
            final json = jsonDecode(response.body);
            final msg = json['msg']?.toString() ?? '';
            if (msg.toLowerCase().contains('file does not exist') || msg.toLowerCase().contains('does not exist')) {
              infoMessage.value = 'Aucun résultat disponible pour ce semestre.';
            } else {
              Alert.error('Erreur', msg.isNotEmpty ? msg : 'Format de réponse invalide');
            }
          } catch (_) {
            Alert.error('Erreur', 'Format de réponse invalide');
          }
        }
      } else {
        print('❌ Erreur ${response.statusCode}: ${response.body}');
        try {
          final json = jsonDecode(response.body);
          final msg = json['msg']?.toString() ?? '';
          if (msg.toLowerCase().contains('file does not exist') || msg.toLowerCase().contains('does not exist')) {
            infoMessage.value = 'Aucun résultat disponible pour ce semestre.';
          } else {
            Alert.error('Erreur', msg.isNotEmpty ? msg : 'Impossible de charger les résultats (${response.statusCode})');
          }
        } catch (_) {
          Alert.error('Erreur', 'Impossible de charger les résultats (${response.statusCode})');
        }
      }
    } catch (e) {
      print('❌ Erreur: $e');
      Alert.error('Erreur', 'Impossible de charger les résultats');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> downloadPDF() async {
    // Recharger si pas encore chargé
    if (pdfBytes.value == null) {
      await loadResultats();
    }
  }
}

