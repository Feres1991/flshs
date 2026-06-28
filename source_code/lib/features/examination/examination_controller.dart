import 'package:get/get.dart';
import 'package:my_school/features/examination/models/calendrier_examen_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/models/user.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'dart:convert';

class ExaminationController extends GetxController {
  final RxBool _isLoading = false.obs;
  final Rx<CalendrierExamenModel?> _calendrierExamen = Rx<CalendrierExamenModel?>(null);
  final RxString _specialite = ''.obs;

  // Track les changements de paramètres pour forcer le refresh du UI
  final RxString _refreshTrigger = 'semestre_1_session_1'.obs;

  int? _semestreId;
  int? _sessionId;

  bool get isLoading => _isLoading.value;
  CalendrierExamenModel? get calendrierExamen => _calendrierExamen.value;
  String get specialite => _specialite.value;
  String get refreshTrigger => _refreshTrigger.value;

  /// Configure le semestre et la session avant de charger les données
  ExaminationController setSemestreAndSession(int? semestre, int? session) {
    _semestreId = semestre;
    _sessionId = session;
    return this;
  }

  /// Recharge les données avec de nouveaux paramètres
  Future<void> reload(int? semestre, int? session) async {
    print('🔄 ========== RELOAD EXAMINATION CONTROLLER ==========');
    print('   - Ancien semestre: $_semestreId, session: $_sessionId');
    print('   - Nouveau semestre: $semestre, session: $session');

    _semestreId = semestre;
    _sessionId = session;

    // Mettre à jour le trigger pour forcer le UI à se mettre à jour
    _refreshTrigger.value = 'semestre_${semestre}_session_$session';

    // Réinitialiser les données avant le rechargement
    _calendrierExamen.value = null;
    _specialite.value = '';

    print('   - Données réinitialisées');
    print('   - Trigger mis à jour: ${_refreshTrigger.value}');
    await fetchCalendrierExamen();
    print('🔄 ========== FIN RELOAD EXAMINATION CONTROLLER ==========');
  }

  @override
  void onInit() {
    super.onInit();
    fetchCalendrierExamen();
  }

  Future<void> fetchCalendrierExamen() async {
    _isLoading.value = true;
    try {
      // Récupérer les données de l'utilisateur connecté
      final userJson = await AppStorage.getUser();
      if (userJson == null) {
        // Utilisateur pas encore connecté, on sort silencieusement
        _isLoading.value = false;
        return;
      }

      final userData = json.decode(userJson);
      final user = User.fromJson(userData);

      // Récupérer l'année universitaire depuis SharedPreferences
      final prefs = await AppStorage.sharedPrefs;
      final anneeId = prefs.getInt('annee_id') ?? user.anneeId ?? EndPoints.anneeId;

      // Construire le body selon le format demandé
      final Map<String, dynamic> body = {
        'annee_id': anneeId,
        'etudiant_id': user.idEtudiant ?? user.id,
      };

      // Ajouter les paramètres selon le type de session
      if (_sessionId == 2) {
        // Contrôle : SANS semestre_id
        body['session_id'] = 2;
        print('📤 Requête calendrier examen (CONTRÔLE) avec body: $body');
      } else {
        // Session principale : avec semestre_id
        body['semestre_id'] = _semestreId ?? 1;
        body['session_id'] = _sessionId ?? 1;
        print('📤 Requête calendrier examen (PRINCIPALE) avec body: $body');
      }

      print('   - ID Étudiant: ${user.idEtudiant ?? user.id}');
      print('   - Année: $anneeId');
      print('   - Semestre: ${_semestreId ?? 1}');
      print('   - Session: ${_sessionId ?? 1}');

      final response = await ApiService().request(
        EndPoints.calendrierExamen,
        method: 'POST',
        body: body,
      );

      print('📥 Réponse calendrier examen: ${response.data}');

      // Vérifier la structure de la réponse
      if (response.data != null && response.data['Surveillance'] != null) {
        final surveillanceData = response.data['Surveillance'];

        // Vérifier si la surveillance est vide
        if (surveillanceData['surveillance'] == null ||
            (surveillanceData['surveillance'] is List &&
             (surveillanceData['surveillance'] as List).isEmpty)) {
          print('⚠️ Calendrier d\'examen vide pour ce semestre/session');
          _calendrierExamen.value = CalendrierExamenModel.fromJson(surveillanceData);
          _specialite.value = surveillanceData['specialite'] ?? '';
        } else {
          print('✅ Calendrier d\'examen chargé avec succès');
          _calendrierExamen.value = CalendrierExamenModel.fromJson(surveillanceData);
          _specialite.value = surveillanceData['specialite'] ?? '';
        }
      } else {
        print('❌ Aucune donnée de surveillance dans la réponse');
        _calendrierExamen.value = null;
        _specialite.value = '';
      }
    } catch (e) {
      print('❌ Erreur calendrier examen: $e');
      _calendrierExamen.value = null;
      _specialite.value = '';
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isLoading.value = false;
    }
  }
}
