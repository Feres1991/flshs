import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_school/features/class_routine/class_schedule_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/strings.dart';

class ClassRoutineController extends GetxController {
  final RxBool _isLoading = false.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;
  final RxList<ClassScheduleModel> _allSchedules = <ClassScheduleModel>[].obs;
  // Semestre 1 : sept(9), oct(10), nov(11), déc(12), jan(1)
  // Semestre 2 : fév(2), mars(3), avr(4), mai(5), juin(6), juil(7), août(8)
  static int _getSemestreFromMonth() {
    final month = DateTime.now().month;
    return [9, 10, 11, 12, 1].contains(month) ? 1 : 2;
  }

  late final RxInt _semestreId = _getSemestreFromMonth().obs;

// ✅ Getters and setters
  bool get isLoading => _isLoading.value;
  set isLoading(bool value) => _isLoading.value = value;

  DateTime get selectedDate => _selectedDate.value;
  set selectedDate(DateTime value) => _selectedDate.value = value;

  List<ClassScheduleModel> get allSchedules => _allSchedules;
  set allSchedules(List<ClassScheduleModel> value) => _allSchedules.value = value;

  int get semestreId => _semestreId.value;
  set semestreId(int value) => _semestreId.value = value;

// ✅ Computed getter
  String get selectedWeekday => DateFormat('EEEE').format(selectedDate); // e.g., "Monday"

  @override
  void onInit() {
    super.onInit();
    fetchClassRoutine();
  }

  List<ClassScheduleModel> get filteredSchedules {
    final filtered = allSchedules.where((item) => item.day.toLowerCase() == selectedWeekday.toLowerCase()).toList();

    // Trier par heure de début (format HH:mm ou HH:mm:ss)
    filtered.sort((a, b) {
      try {
        // Extraire l'heure et les minutes pour comparaison
        final timeA = a.start.split(':');
        final timeB = b.start.split(':');

        final hourA = int.parse(timeA[0]);
        final hourB = int.parse(timeB[0]);

        if (hourA != hourB) {
          return hourA.compareTo(hourB);
        }

        // Si les heures sont égales, comparer les minutes
        final minA = timeA.length > 1 ? int.parse(timeA[1]) : 0;
        final minB = timeB.length > 1 ? int.parse(timeB[1]) : 0;

        return minA.compareTo(minB);
      } catch (e) {
        // Si le parsing échoue, faire une comparaison de string simple
        return a.start.compareTo(b.start);
      }
    });

    return filtered;
  }

  Future<void> fetchClassRoutine() async {
    isLoading = true;

    try {
      print('📚 Chargement de l\'emploi du temps...');

      // Récupérer les infos de l'utilisateur connecté
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        // Utilisateur pas encore connecté, on sort silencieusement
        isLoading = false;
        return;
      }

      final userData = jsonDecode(userJson);
      final etudiantId = userData['id_etudiant'] ?? userData['id'];
      final anneeId = userData['annee_id'] ?? EndPoints.anneeId;

      print('👤 Récupération emploi pour:');
      print('   - Étudiant ID: $etudiantId');
      print('   - Année ID: $anneeId');
      print('   - Semestre ID: $semestreId');

      final body = {
        'annee_id': anneeId,
        'etudiant_id': etudiantId,
        'semestre_id': semestreId,
      };

      final response = await ApiService().request(
        EndPoints.emploiByEtudiant,
        method: 'POST',
        body: body,
      );

      print('📥 Réponse reçue: ${response.success}');

      if (response.success) {
        final data = response.data;

        print('📊 Structure de la réponse:');
        print('   - Keys disponibles: ${data.keys.toList()}');

        // L'API renvoie data['emploi'] qui est une liste avec un seul élément contenant la structure complète
        if (data['emploi'] != null && data['emploi'] is List && (data['emploi'] as List).isNotEmpty) {
          final emploiData = data['emploi'][0]; // Premier élément de la liste

          print('   - Semestre: ${emploiData['semestre']}');
          print('   - Groupe: ${emploiData['group']}');
          print('   - Nombre de jours: ${(emploiData['jours'] as List?)?.length ?? 0}');
          print('   - Nombre de quarts: ${(emploiData['quarts'] as List?)?.length ?? 0}');

          // Utiliser la méthode statique fromBackendApi pour parser la structure complexe
          allSchedules = ClassScheduleModel.fromBackendApi(emploiData);

          print('📊 Nombre de cours trouvés: ${allSchedules.length}');
          print('✅ Emploi du temps chargé avec succès');

          // Afficher un échantillon des cours
          if (allSchedules.isNotEmpty) {
            print('📝 Exemple de cours:');
            final sample = allSchedules.take(3);
            for (var schedule in sample) {
              print('   - ${schedule.day}: ${schedule.subject} (${schedule.start}-${schedule.end}) - ${schedule.teacher}');
            }
          }
        } else {
          print('⚠️ Aucune donnée emploi trouvée');
          allSchedules = [];
        }
      } else {
        throw ApiError(response.message ?? 'Erreur lors du chargement');
      }
    } catch (e) {
      print('❌ Erreur chargement emploi: $e');
      allSchedules.clear();
      Alert.error("Erreur", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      isLoading = false;
    }
  }

  void preMonth() => selectedDate = DateTime(selectedDate.year, selectedDate.month - 1, selectedDate.day);
  void nextMonth() => selectedDate = DateTime(selectedDate.year, selectedDate.month + 1, selectedDate.day);
}
