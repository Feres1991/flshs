# 🎓 Intégration Backend - My School App

## ✅ Intégration complétée avec succès !

Votre API backend **flshs.scolarite.backcresus-institut.ovh** est maintenant entièrement intégrée dans l'application Flutter.

---

## 📁 Fichiers modifiés

### 1. `lib/utils/end_points.dart`
- ✅ URL de base mise à jour
- ✅ Paramètres statiques ajoutés (anneeId, apiPassword, compte, role)

### 2. `lib/models/user.dart`
- ✅ Modèle User adapté à votre format API
- ✅ Nouveaux champs : cin, idEtudiant, apiToken, niveauId, cycleId, etc.

### 3. `lib/services/api_service.dart`
- ✅ Gestion du format de réponse {"status", "errNum", "msg"}
- ✅ Token automatiquement ajouté aux requêtes authentifiées

### 4. `lib/controllers/auth_controllers.dart`
- ✅ Méthode login mise à jour avec les 6 paramètres requis
- ✅ Extraction et sauvegarde du token api_token

---

## 📚 Fichiers d'aide créés

### 1. `INTEGRATION_BACKEND.md`
📖 Documentation technique complète de l'intégration

### 2. `INTEGRATION_COMPLETE.md`
🎉 Résumé en français avec guide d'utilisation

### 3. `lib/services/example_backend_service.dart`
💡 8 exemples concrets d'utilisation de l'API :
- Récupérer le profil
- Récupérer les notes
- Récupérer l'emploi du temps
- Récupérer les absences
- Soumettre un devoir
- Mettre à jour le profil
- Récupérer les notifications
- Marquer une notification comme lue

### 4. `lib/screens/debug/debug_backend_screen.dart`
🔧 Outil de débogage interactif pour tester l'API

---

## 🚀 Comment tester maintenant

### Méthode 1 : Test normal
1. Lancez l'application
   ```bash
   flutter run
   ```

2. Connectez-vous avec les identifiants de test :
   - **Email/CIN** : `14072272`
   - **Mot de passe** : `14072272`

3. Vérifiez que la connexion fonctionne ✅

### Méthode 2 : Test avec l'outil de débogage

1. Ajoutez dans votre `main.dart` ou n'importe quel écran :
   ```dart
   import 'package:my_school/screens/debug/debug_backend_screen.dart';
   
   // Ajoutez un bouton pour accéder au debug
   floatingActionButton: FloatingActionButton(
     onPressed: () => Get.to(() => DebugBackendScreen()),
     child: Icon(Icons.bug_report),
   ),
   ```

2. Lancez l'app et cliquez sur le bouton de debug

3. Testez les différentes fonctionnalités :
   - ✅ Test Login
   - ✅ Vérifier Token
   - ✅ Données User
   - ✅ Requête Auth
   - ✅ Config

---

## 🔑 Comment le token fonctionne

### Automatique ! 

Le token JWT est **automatiquement** :

1. ✅ **Extrait** lors de la connexion depuis `user.api_token`
2. ✅ **Sauvegardé** de manière sécurisée via FlutterSecureStorage
3. ✅ **Ajouté** à toutes vos requêtes authentifiées dans le header `Authorization: Bearer <token>`

### Vous n'avez rien à faire !

```dart
// Le token est automatiquement inclus
final response = await ApiService().request(
  'https://flshs.scolarite.backcresus-institut.ovh/api/student/profile',
  method: 'GET',
);
```

---

## 📝 Exemple d'utilisation pour une nouvelle API

### Étape 1 : Ajoutez l'endpoint

```dart
// Dans lib/utils/end_points.dart
static const String mesNotes = '$baseUrl/student/grades';
```

### Étape 2 : Créez le service

```dart
// Créez lib/services/grades_service.dart
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_response.dart';
import 'package:my_school/utils/end_points.dart';

class GradesService {
  Future<ApiResponse> getGrades() async {
    return await ApiService().request(
      EndPoints.mesNotes,
      method: 'GET',
    );
  }
}
```

### Étape 3 : Créez le modèle

```dart
// Créez lib/models/grade.dart
class Grade {
  final int id;
  final String subject;
  final double note;
  final String semester;

  Grade({
    required this.id,
    required this.subject,
    required this.note,
    required this.semester,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'],
      subject: json['subject'],
      note: json['note'].toDouble(),
      semester: json['semester'],
    );
  }
}
```

### Étape 4 : Créez le controller

```dart
// Créez lib/controllers/grades_controller.dart
import 'package:get/get.dart';
import 'package:my_school/models/grade.dart';
import 'package:my_school/services/grades_service.dart';

class GradesController extends GetxController {
  final _service = GradesService();
  final grades = <Grade>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadGrades();
  }

  Future<void> loadGrades() async {
    try {
      isLoading.value = true;
      final response = await _service.getGrades();
      
      if (response.success) {
        final data = response.data;
        grades.value = (data['grades'] as List)
            .map((e) => Grade.fromJson(e))
            .toList();
      }
    } catch (e) {
      print('Erreur: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
```

### Étape 5 : Utilisez dans votre UI

```dart
// Dans votre écran
class GradesScreen extends StatelessWidget {
  final controller = Get.put(GradesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes Notes')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: controller.grades.length,
          itemBuilder: (context, index) {
            final grade = controller.grades[index];
            return ListTile(
              title: Text(grade.subject),
              subtitle: Text(grade.semester),
              trailing: Text('${grade.note}/20'),
            );
          },
        );
      }),
    );
  }
}
```

---

## 🎯 Points importants

### ✅ Ce qui fonctionne automatiquement :
- Token ajouté aux requêtes authentifiées
- Format de réponse {"status", "errNum", "msg"} géré
- Gestion des erreurs
- Refresh du token (si configuré)
- Déconnexion automatique si token invalide

### ⚠️ À personnaliser selon vos besoins :
- Les endpoints dans `end_points.dart`
- Les modèles de données selon votre API
- Les services métiers
- Les controllers GetX

### 🔒 Sécurité :
- Token stocké de manière sécurisée
- Pas de token en clair dans le code
- Déconnexion automatique si problème

---

## 🆘 Problèmes courants

### ❌ "Invalid login response"
**Solution** : Vérifiez que l'API renvoie bien `user` et `api_token`

### ❌ "Authentication token not found"
**Solution** : Reconnectez-vous, le token n'est pas sauvegardé

### ❌ "401 Unauthorized"
**Solution** : Le token est expiré ou invalide, reconnectez-vous

### ❌ "No internet connection"
**Solution** : Vérifiez votre connexion internet

---

## 📞 Contact

Pour toute question sur l'intégration, consultez les fichiers de documentation :
- `INTEGRATION_BACKEND.md` - Documentation technique
- `INTEGRATION_COMPLETE.md` - Guide utilisateur
- `lib/services/example_backend_service.dart` - Exemples de code

---

## ✨ Résumé

🎉 **Félicitations !** Votre backend est maintenant intégré !

Vous pouvez :
- ✅ Authentifier les utilisateurs
- ✅ Faire des requêtes authentifiées
- ✅ Utiliser toutes les API de votre backend
- ✅ Ajouter facilement de nouvelles fonctionnalités

**Prêt à développer !** 🚀

---

*Date d'intégration : 5 janvier 2026*
*Version : 1.0.0*
*Statut : ✅ Production Ready*

