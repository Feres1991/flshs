# Intégration API Calendrier des Examens

## Date
8 janvier 2026

## Description
Intégration complète de l'API `calendrier_examen` pour afficher le calendrier des examens des étudiants.

## API Endpoint
- **URL**: `https://flshs.scolarite.backcresus-institut.ovh/api/examen/final/calendrier_examen`
- **Méthode**: POST
- **Authentification**: Requise (Bearer Token)

### Paramètres
```json
{
  "annee_id": 4,
  "etudiant_id": 10356,
  "semestre_id": 1,
  "session_id": 1
}
```

### Réponse (Exemple)
```json
{
  "status": 200,
  "errNum": "200",
  "msg": "Surveillance generated successfully",
  "Surveillance": {
    "specialite": "LI Anglais : Tronc Commun",
    "surveillance": [
      {
        "date": "08/01/2026",
        "jour": "Jeudi",
        "detail": [
          {
            "matiere": "poetry/drama/novel : poetry",
            "quart": "08h:30 - 10:30",
            "salle": "Salle11"
          }
        ]
      }
    ]
  }
}
```

## Fichiers Modifiés

### 1. Modèles de données
#### `lib/features/examination/models/calendrier_examen_model.dart` (CRÉÉ)
- ✅ **CalendrierExamenModel**: Modèle principal contenant la spécialité et la liste des jours d'examen
- ✅ **JourExamen**: Modèle pour un jour d'examen (date, jour, détails)
- ✅ **DetailExamen**: Modèle pour les détails d'un examen (matière, horaire, salle)

### 2. Contrôleur
#### `lib/features/examination/examination_controller.dart` (MODIFIÉ)
- ✅ Remplacement de l'ancienne logique avec `ExaminationModel`
- ✅ Utilisation du nouveau modèle `CalendrierExamenModel`
- ✅ Récupération automatique des données de l'étudiant connecté via `AppStorage.getUser()`
- ✅ Construction automatique des paramètres : `annee_id`, `etudiant_id`, `semestre_id`, `session_id`
- ✅ Gestion des erreurs et affichage d'alertes
- ✅ Logs détaillés pour le debugging

### 3. Widget d'affichage
#### `lib/features/examination/widgets/calendrier_examen_card.dart` (CRÉÉ)
- ✅ Affichage d'un jour d'examen avec une carte élégante
- ✅ En-tête avec icône calendrier, date et jour
- ✅ Liste des examens du jour avec :
  - Nom de la matière
  - Horaire avec icône horloge
  - Salle avec icône
- ✅ Design responsive avec `flutter_screenutil`

### 4. Écran principal
#### `lib/features/examination/examination_screen.dart` (MODIFIÉ)
- ✅ Adaptation pour afficher le calendrier au lieu de l'ancien format
- ✅ Affichage de la spécialité de l'étudiant dans un encadré
- ✅ Titre "Calendrier des examens"
- ✅ Liste scrollable de toutes les cartes d'examen
- ✅ Gestion de l'état de chargement
- ✅ Affichage "Aucune donnée" si pas d'examen

### 5. Services
#### `lib/services/app_storage.dart` (MODIFIÉ)
- ✅ Ajout de la méthode `saveUser(String userJson)` pour sauvegarder les données utilisateur
- ✅ Ajout de la méthode `getUser()` pour récupérer les données utilisateur
- ✅ Clé de stockage : `'user'` dans SharedPreferences

#### `lib/utils/end_points.dart` (MODIFIÉ)
- ✅ Ajout de l'endpoint : `static const String calendrierExamen = '$baseUrl/examen/final/calendrier_examen';`

## Fonctionnalités

### 1. Chargement automatique
Au démarrage de l'écran :
1. Récupération de l'utilisateur connecté depuis le stockage local
2. Extraction de `id_etudiant` et `annee_id`
3. Appel automatique de l'API avec les bons paramètres
4. Affichage du calendrier

### 2. Affichage du calendrier
- **Spécialité** : Affichée en haut de la page dans un encadré
- **Liste des jours** : Chaque jour d'examen est affiché dans une carte séparée
- **Détails par examen** : Matière, horaire et salle clairement visibles

### 3. Design
- Interface moderne et épurée
- Couleurs cohérentes avec le thème de l'application
- Responsive (s'adapte à toutes les tailles d'écran)
- Icônes significatives pour faciliter la lecture

## TODO / Améliorations futures

### 1. Paramètres dynamiques
Actuellement, `semestre_id` et `session_id` sont fixés à `1`. Il faudrait :
- Ajouter un sélecteur de semestre dans l'interface
- Ajouter un sélecteur de session
- Permettre à l'utilisateur de changer ces paramètres

### 2. Fonctionnalités supplémentaires
- [ ] Bouton de rafraîchissement
- [ ] Téléchargement du calendrier en PDF
- [ ] Notifications avant un examen
- [ ] Ajout au calendrier du téléphone
- [ ] Export iCal
- [ ] Vue en mode calendrier (avec dates visuelles)

### 3. Optimisations
- [ ] Mise en cache des données
- [ ] Pull-to-refresh
- [ ] Mode hors ligne

## Notes techniques

### Format de date
L'API retourne les dates au format `"dd/MM/yyyy"` (ex: "08/01/2026")
- Parsing avec `DateFormat('dd/MM/yyyy')`
- Gestion des erreurs de parsing

### Gestion des erreurs
- Si l'utilisateur n'est pas connecté : Exception levée
- Si l'API échoue : Affichage d'une alerte et liste vide
- Si pas de données : Message "Aucune donnée trouvée"

### Logs
Des logs détaillés sont disponibles pour le debugging :
- `📤 Requête calendrier examen avec body: {...}`
- `📥 Réponse calendrier examen: {...}`
- `❌ Erreur calendrier examen: {...}`

## Test
Pour tester l'intégration :
1. Se connecter avec un compte étudiant valide
2. Naviguer vers l'écran "Examens"
3. Vérifier que le calendrier s'affiche correctement
4. Vérifier que la spécialité est affichée
5. Vérifier que tous les examens sont listés par date

## Dépendances
- `get`: État réactif avec GetX
- `flutter_screenutil`: Design responsive
- `intl`: Formatage des dates
- `flutter_secure_storage`: Stockage sécurisé du token
- `shared_preferences`: Stockage des données utilisateur

