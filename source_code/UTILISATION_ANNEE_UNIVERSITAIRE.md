# Utilisation de l'Année Universitaire

## 📋 Vue d'ensemble

L'année universitaire sélectionnée lors de la connexion est maintenant enregistrée et disponible dans toute l'application.

## 💾 Enregistrement

L'année universitaire est enregistrée automatiquement lors de la connexion dans :
- `SharedPreferences` avec la clé `'annee_id'`
- Le body de la requête de login est envoyé à l'API

## 🔍 Récupération dans l'application

### Méthode 1 : Via AuthController

```dart
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';

// Dans votre widget ou controller
final authController = Get.find<AuthController>();

// Récupérer l'année universitaire
final anneeId = await authController.getStoredAnneeId();

if (anneeId != null) {
  print('Année universitaire actuelle: $anneeId');
  // Utiliser anneeId dans vos appels API
}
```

### Méthode 2 : Via SharedPreferences directement

```dart
import 'package:my_school/services/app_storage.dart';

// Récupérer l'année
final prefs = await AppStorage.sharedPrefs;
final anneeId = prefs.getInt('annee_id');

if (anneeId != null) {
  // Utiliser anneeId
  print('Année: $anneeId');
}
```

## 📤 Utilisation dans les appels API

### Exemple 1 : Calendrier d'examens

```dart
Future<void> getCalendrierExamen() async {
  final authController = Get.find<AuthController>();
  final anneeId = await authController.getStoredAnneeId();
  final etudiantId = authController.user?.idEtudiant;

  if (anneeId == null || etudiantId == null) {
    print('❌ Données manquantes');
    return;
  }

  final response = await ApiService().request(
    '/examen/final/calendrier_examen',
    method: 'POST',
    body: {
      'annee_id': anneeId,
      'etudiant_id': etudiantId,
      'semestre_id': 1,
      'session_id': 1,
    },
  );

  if (response.success) {
    // Traiter les données
    print('✅ Calendrier récupéré');
  }
}
```

### Exemple 2 : Emploi du temps

```dart
Future<void> getEmploiDuTemps() async {
  final authController = Get.find<AuthController>();
  final anneeId = await authController.getStoredAnneeId();
  final etudiantId = authController.user?.idEtudiant;

  final response = await ApiService().request(
    '/emploi_du_temps/etudiant',
    method: 'POST',
    body: {
      'annee_id': anneeId,
      'etudiant_id': etudiantId,
    },
  );

  // Traiter la réponse
}
```

## 🔄 Mise à jour de l'année universitaire

Si vous souhaitez permettre à l'utilisateur de changer d'année universitaire :

```dart
Future<void> changeAnneeUniversitaire(int newAnneeId) async {
  final authController = Get.find<AuthController>();
  
  // Sauvegarder la nouvelle année
  await authController.saveAnneeId(newAnneeId);
  
  // Recharger les données utilisateur si nécessaire
  await authController.loadUser();
  
  // Afficher un message de succès
  Get.snackbar('Succès', 'Année universitaire mise à jour');
}
```

## 🚪 Déconnexion

L'année universitaire est automatiquement supprimée lors de la déconnexion (via `AppStorage.clearSecureData()`).

## ⚠️ Important

- L'année universitaire est **requise** pour la plupart des appels API
- Elle est **automatiquement enregistrée** lors de la connexion
- Elle persiste entre les sessions de l'application
- Elle est **supprimée** lors de la déconnexion

## 📝 Exemple complet dans un Controller

```dart
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/services/api_service.dart';

class ExamenController extends GetxController {
  final authController = Get.find<AuthController>();
  final apiService = ApiService();
  
  final RxBool isLoading = false.obs;
  final RxList calendrierExamens = [].obs;

  Future<void> loadCalendrierExamen() async {
    try {
      isLoading.value = true;

      // Récupérer l'année universitaire stockée
      final anneeId = await authController.getStoredAnneeId();
      final etudiantId = authController.user?.idEtudiant;

      if (anneeId == null) {
        Get.snackbar('Erreur', 'Année universitaire non trouvée');
        return;
      }

      if (etudiantId == null) {
        Get.snackbar('Erreur', 'Étudiant non connecté');
        return;
      }

      final response = await apiService.request(
        '/examen/final/calendrier_examen',
        method: 'POST',
        body: {
          'annee_id': anneeId,
          'etudiant_id': etudiantId,
          'semestre_id': 1,
          'session_id': 1,
        },
      );

      if (response.success) {
        calendrierExamens.value = response.data['Surveillance']['surveillance'];
        Get.snackbar('Succès', 'Calendrier chargé');
      }
    } catch (e) {
      Get.snackbar('Erreur', 'Impossible de charger le calendrier');
      print('❌ Erreur: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
```

## 🎯 Résumé

✅ L'année universitaire est **enregistrée automatiquement** lors de la connexion  
✅ Elle est **disponible partout** dans l'application  
✅ Elle peut être **récupérée facilement** via `AuthController.getStoredAnneeId()`  
✅ Elle est **utilisée dans tous les appels API** qui en ont besoin  
✅ Elle est **supprimée automatiquement** lors de la déconnexion

