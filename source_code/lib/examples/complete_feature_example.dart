import 'package:get/get.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_response.dart';

/// Exemple complet d'intégration d'une nouvelle fonctionnalité
///
/// SCÉNARIO : Afficher la liste des notes d'un étudiant
///
/// Ce fichier contient un exemple complet de A à Z :
/// 1. Modèle de données
/// 2. Service API
/// 3. Controller GetX
/// 4. Widget UI
///
/// Copiez et adaptez ce code pour vos propres fonctionnalités !

// ============================================================================
// 1. MODÈLE DE DONNÉES
// ============================================================================

/// Modèle pour une note
class Grade {
  final int id;
  final String matiere;
  final double note;
  final double noteMax;
  final String semestre;
  final String dateExamen;
  final String? commentaire;

  Grade({
    required this.id,
    required this.matiere,
    required this.note,
    required this.noteMax,
    required this.semestre,
    required this.dateExamen,
    this.commentaire,
  });

  /// Crée une instance depuis JSON (réponse API)
  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'],
      matiere: json['matiere'] ?? json['subject'] ?? '',
      note: (json['note'] ?? 0).toDouble(),
      noteMax: (json['note_max'] ?? 20).toDouble(),
      semestre: json['semestre'] ?? json['semester'] ?? '',
      dateExamen: json['date_examen'] ?? json['exam_date'] ?? '',
      commentaire: json['commentaire'] ?? json['comment'],
    );
  }

  /// Convertit en JSON (pour sauvegarder)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'matiere': matiere,
      'note': note,
      'note_max': noteMax,
      'semestre': semestre,
      'date_examen': dateExamen,
      'commentaire': commentaire,
    };
  }

  /// Calcule le pourcentage
  double get percentage => (note / noteMax) * 100;

  /// Statut (réussi/échoué)
  bool get isPassed => percentage >= 50;
}

// ============================================================================
// 2. SERVICE API
// ============================================================================

/// Service pour gérer les notes
class GradesService {
  /// Récupère toutes les notes de l'étudiant connecté
  ///
  /// Endpoint supposé : GET /api/student/grades
  Future<ApiResponse> getGrades({String? semestre}) async {
    try {
      String url = 'https://flshs.scolarite.backcresus-institut.ovh/api/student/grades';

      if (semestre != null) {
        url += '?semestre=$semestre';
      }

      return await ApiService().request(url, method: 'GET');
    } catch (e) {
      rethrow;
    }
  }

  /// Récupère les détails d'une note spécifique
  ///
  /// Endpoint supposé : GET /api/student/grades/{id}
  Future<ApiResponse> getGradeDetail(int gradeId) async {
    try {
      return await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/grades/$gradeId',
        method: 'GET',
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Récupère la moyenne par matière
  ///
  /// Endpoint supposé : GET /api/student/grades/averages
  Future<ApiResponse> getAverages() async {
    try {
      return await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/student/grades/averages',
        method: 'GET',
      );
    } catch (e) {
      rethrow;
    }
  }
}

// ============================================================================
// 3. CONTROLLER GETX
// ============================================================================

/// Controller pour gérer les notes
class GradesController extends GetxController {
  final GradesService _service = GradesService();

  // États observables
  final grades = <Grade>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedSemestre = Rxn<String>();

  // Données calculées
  double get moyenneGenerale {
    if (grades.isEmpty) return 0;
    final total = grades.fold<double>(0, (sum, grade) => sum + grade.percentage);
    return total / grades.length;
  }

  int get nombreMatieres => grades.length;

  int get nombreReussites => grades.where((g) => g.isPassed).length;

  int get nombreEchecs => grades.where((g) => !g.isPassed).length;

  @override
  void onInit() {
    super.onInit();
    loadGrades();
  }

  /// Charge toutes les notes
  Future<void> loadGrades() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _service.getGrades(
        semestre: selectedSemestre.value,
      );

      if (response.success) {
        final data = response.data;

        // Adapter selon le format de votre API
        // Exemple 1 : Si les notes sont directement dans data['grades']
        if (data['grades'] != null) {
          grades.value = (data['grades'] as List)
              .map((e) => Grade.fromJson(e))
              .toList();
        }
        // Exemple 2 : Si les notes sont dans data['data']
        else if (data['data'] != null) {
          grades.value = (data['data'] as List)
              .map((e) => Grade.fromJson(e))
              .toList();
        }
        // Exemple 3 : Si les notes sont directement dans data
        else if (data is List) {
          grades.value = data.map((e) => Grade.fromJson(e)).toList();
        }

        // Trier par date (plus récent en premier)
        grades.sort((a, b) => b.dateExamen.compareTo(a.dateExamen));

      } else {
        errorMessage.value = response.message ?? 'Erreur lors du chargement';
      }
    } catch (e) {
      errorMessage.value = 'Erreur: $e';
      print('Erreur loadGrades: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Filtre par semestre
  void filterBySemestre(String? semestre) {
    selectedSemestre.value = semestre;
    loadGrades();
  }

  /// Rafraîchir les données
  Future<void> refresh() async {
    await loadGrades();
  }
}

// ============================================================================
// 4. WIDGET UI (Exemple simple)
// ============================================================================

// UTILISATION dans votre écran :
/*

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GradesController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Obx(() {
        // État de chargement
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Erreur
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(controller.errorMessage.value),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.loadGrades,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        // Aucune note
        if (controller.grades.isEmpty) {
          return const Center(
            child: Text('Aucune note disponible'),
          );
        }

        // Liste des notes
        return Column(
          children: [
            // Résumé
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatCard(
                    'Moyenne',
                    '${controller.moyenneGenerale.toStringAsFixed(1)}%',
                    Icons.analytics,
                  ),
                  _buildStatCard(
                    'Matières',
                    '${controller.nombreMatieres}',
                    Icons.book,
                  ),
                  _buildStatCard(
                    'Réussites',
                    '${controller.nombreReussites}',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ],
              ),
            ),

            // Liste
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refresh,
                child: ListView.builder(
                  itemCount: controller.grades.length,
                  itemBuilder: (context, index) {
                    final grade = controller.grades[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: grade.isPassed
                              ? Colors.green
                              : Colors.red,
                          child: Text(
                            '${grade.note.toStringAsFixed(1)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(grade.matiere),
                        subtitle: Text(
                          '${grade.semestre} • ${grade.dateExamen}',
                        ),
                        trailing: Text(
                          '${grade.percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: grade.isPassed
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, [Color? color]) {
    return Column(
      children: [
        Icon(icon, color: color ?? Colors.blue),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

*/

// ============================================================================
// CHECKLIST POUR AJOUTER UNE NOUVELLE FONCTIONNALITÉ
// ============================================================================

/*

✅ ÉTAPE 1 : Créer le modèle (Grade.dart dans cet exemple)
   - Définir les propriétés
   - Créer fromJson() pour parser l'API
   - Créer toJson() pour sauvegarder
   - Ajouter des getters calculés si nécessaire

✅ ÉTAPE 2 : Créer le service (GradesService dans cet exemple)
   - Créer les méthodes pour appeler l'API
   - Utiliser ApiService().request() pour les requêtes authentifiées
   - Gérer les paramètres (query params, body, etc.)

✅ ÉTAPE 3 : Créer le controller (GradesController dans cet exemple)
   - Étendre GetxController
   - Créer les observables (.obs)
   - Implémenter la logique métier
   - Gérer les états (loading, error, success)

✅ ÉTAPE 4 : Créer l'UI
   - Utiliser Get.put() pour initialiser le controller
   - Wrapper avec Obx() pour réactivité
   - Gérer les états (loading, error, empty, data)
   - Ajouter pull-to-refresh si nécessaire

✅ ÉTAPE 5 : Tester
   - Tester le chargement
   - Tester les erreurs
   - Tester le rafraîchissement
   - Vérifier la réactivité

*/

