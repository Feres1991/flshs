# Intégration API Backend

## Configuration

L'application est maintenant configurée pour utiliser l'API backend de votre système scolaire.

### URL de base
```
https://flshs.scolarite.backcresus-institut.ovh/api
```

### Paramètres d'authentification (statiques)

Les paramètres suivants sont configurés dans `lib/utils/end_points.dart` :

- `anneeId` : 4
- `apiPassword` : 3KbmGc5tZhuDbPtb
- `compte` : 3 (statique pour le profil étudiant)
- `role` : 3 (statique pour le profil étudiant)

## Authentification

### Endpoint : `/api/login`
**Méthode** : POST

### Corps de la requête
```json
{
    "annee_id": 4,
    "API_PASSWORD": "3KbmGc5tZhuDbPtb",
    "compte": 3,
    "email": "14072272",
    "password": "14072272",
    "role": 3
}
```

### Réponse
```json
{
    "status": 200,
    "errNum": "200",
    "msg": "ok",
    "user": {
        "id": 9459,
        "name": "ABDALLAH NOUR ISLAM",
        "email": "",
        "cin": "14072272",
        "id_etudiant": 10356,
        "active": 1,
        "annee_id": 4,
        "created_at": "2025-11-17T12:10:12.000000Z",
        "updated_at": "2025-11-17T12:10:12.000000Z",
        "deleted_at": null,
        "api_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
        "niveau_id": 1,
        "cycle_id": 1
    }
}
```

## Gestion du Token

Le token JWT (`api_token`) est automatiquement :
1. **Extrait** de la réponse d'authentification
2. **Sauvegardé** de manière sécurisée via `AppStorage.saveAccessToken()`
3. **Ajouté automatiquement** à toutes les requêtes authentifiées dans l'en-tête `Authorization: Bearer <token>`

### Utilisation dans les requêtes authentifiées

Pour toutes les autres API qui nécessitent l'authentification :

```dart
// Requête authentifiée automatique
final response = await ApiService().request(
  'https://flshs.scolarite.backcresus-institut.ovh/api/votre-endpoint',
  method: 'GET',
);
```

Le token sera automatiquement ajouté par `ApiService`.

## Modifications effectuées

### 1. `lib/utils/end_points.dart`
- Mise à jour de `baseUrl` vers votre API
- Ajout des constantes d'authentification (`anneeId`, `apiPassword`, `compte`, `role`)

### 2. `lib/models/user.dart`
- Ajout des champs spécifiques à votre API :
  - `cin` (numéro d'identification)
  - `idEtudiant` (ID étudiant)
  - `active` (statut actif)
  - `anneeId` (année académique)
  - `apiToken` (token JWT)
  - `niveauId` (niveau d'études)
  - `cycleId` (cycle d'études)
  - Timestamps (`createdAt`, `updatedAt`, `deletedAt`)

### 3. `lib/services/api_service.dart`
- Ajout de la gestion du format de réponse spécifique :
  ```json
  {
    "status": 200,
    "errNum": "200",
    "msg": "ok",
    ...
  }
  ```
- Conversion automatique vers le format `ApiResponse` standard

### 4. `lib/controllers/auth_controllers.dart`
- Mise à jour de la méthode `login()` pour envoyer tous les paramètres requis
- Mise à jour de `loginUser()` pour gérer `api_token` au lieu de `access_token`

## Test de l'intégration

Pour tester l'authentification :

1. Lancez l'application
2. Utilisez les identifiants de test :
   - **Email/CIN** : 14072272
   - **Mot de passe** : 14072272

3. Le token sera automatiquement enregistré et utilisé pour toutes les requêtes suivantes

## Ajout de nouvelles API

Pour ajouter un nouveau endpoint :

1. **Ajoutez l'endpoint dans `end_points.dart`** :
```dart
static const String monEndpoint = '$baseUrl/mon-endpoint';
```

2. **Créez le service/controller correspondant** :
```dart
Future<ApiResponse> getMesData() async {
  return await ApiService().request(
    EndPoints.monEndpoint,
    method: 'GET',
  );
}
```

Le token sera automatiquement inclus dans la requête.

## Notes importantes

- Le token JWT a une durée de vie limitée (vérifiez le champ `exp` dans le payload)
- Gérez le refresh du token si nécessaire via `EndPoints.refreshToken`
- Le format de réponse avec `status`, `errNum`, `msg` est géré automatiquement
- Tous les appels API authentifiés incluent automatiquement le header `Authorization: Bearer <token>`

## Support

En cas de problème avec l'API :
1. Vérifiez que le token est bien sauvegardé : utilisez `await AppStorage.getAccessToken()`
2. Vérifiez la console pour les messages d'erreur détaillés
3. Assurez-vous que les paramètres statiques dans `end_points.dart` sont corrects

