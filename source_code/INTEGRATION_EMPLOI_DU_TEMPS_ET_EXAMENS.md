# ✅ Intégration Emploi du Temps et Calendrier d'Examens

## 📋 Résumé des modifications

Cette intégration permet d'afficher l'emploi du temps par semestre et le calendrier d'examens avec les paramètres appropriés.

---

## 🗂️ Fichiers créés

### 1. `lib/screens/emploi_du_temps/emploi_du_temps_screen.dart`
- **Description** : Écran pour afficher l'emploi du temps d'un semestre spécifique
- **Paramètres** :
  - `semestreId` : ID du semestre (1 ou 2)
  - `semestreLabel` : Libellé du semestre ("Semestre 1" ou "Semestre 2")
- **Fonctionnalités** :
  - Affichage du PDF de l'emploi du temps
  - Gestion des erreurs avec message explicite
  - Bouton d'actualisation
  - Récupération automatique de l'ID étudiant et année universitaire

### 2. `lib/services/emploi_du_temps_service.dart`
- **Description** : Service pour récupérer l'emploi du temps depuis l'API
- **API utilisée** : `GET /impression_group_shedule_etudiant/{etudiant_id}/{semestre_id}/{annee_id}`
- **Méthodes** :
  - `getEmploiDuTemps()` : Récupère l'emploi du temps avec tous les paramètres
  - `getEmploiDuTempsBySemestre()` : Récupère pour l'utilisateur connecté
- **Gestion** :
  - Récupération automatique de l'étudiant ID depuis le storage
  - Récupération automatique de l'année universitaire depuis le storage
  - Support PDF et images
  - Logs détaillés pour le débogage

---

## 🔧 Fichiers modifiés

### 1. `lib/screens/home_screen.dart`
**Modifications** :
- Import du nouvel écran `EmploiDuTempsScreen`
- Section "Emploi du temps" :
  ```dart
  _SectionItem(
    title: 'Semestre 1',
    icon: Icons.calendar_month,
    onTap: () => Get.to(() => EmploiDuTempsScreen(
      semestreId: 1,
      semestreLabel: 'Semestre 1',
    )),
  ),
  ```
- Section "Calendrier examen" avec paramètres :
  ```dart
  _SectionItem(
    title: 'Principale\nSemestre 1',
    icon: Icons.calendar_today,
    onTap: () => Get.to(() => ExaminationScreen(
      semestreId: 1,
      sessionId: 1,
      title: 'Examen Principale S1',
    )),
  ),
  ```
- Suppression des imports inutilisés
- Correction des warnings `withOpacity` en `withValues`

### 2. `lib/features/examination/examination_screen.dart`
**Modifications** :
- Ajout des paramètres :
  - `semestreId` : ID du semestre
  - `sessionId` : ID de la session (1 = Principale, 2 = Contrôle)
  - `title` : Titre personnalisé de l'écran
- Initialisation du contrôleur avec les paramètres
- **Message amélioré** quand le calendrier est vide :
  ```dart
  if (calendrier == null || calendrier.surveillance.isEmpty) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.calendar_today_outlined, size: 80),
          Text('Calendrier d\'examen non disponible'),
          Text('Aucun examen n\'est programmé pour le moment.'),
          ElevatedButton.icon(
            onPressed: () => controller.fetchCalendrierExamen(),
            icon: Icon(Icons.refresh),
            label: Text('Actualiser'),
          ),
        ],
      ),
    );
  }
  ```
- Tag unique pour chaque combinaison semestre/session
- Suppression de l'import inutilisé `no_data.dart`

### 3. `lib/features/examination/examination_controller.dart`
**Modifications** :
- Ajout des variables d'instance `_semestreId` et `_sessionId`
- Méthode `setSemestreAndSession()` pour configurer les paramètres
- Récupération de l'année universitaire depuis `SharedPreferences`
- **Gestion spéciale pour la session Contrôle** : Le `semestre_id` n'est pas envoyé quand `session_id = 2`
  ```dart
  if (_sessionId != 2) {
    body['semestre_id'] = _semestreId ?? 1;
  }
  ```
- **Logs améliorés** :
  ```dart
  print('⚠️ Calendrier d\'examen vide pour ce semestre/session');
  print('✅ Calendrier d\'examen chargé avec succès');
  print('❌ Aucune donnée de surveillance dans la réponse');
  ```
- Détection des cas où la surveillance est vide avec message explicite

---

## 🎯 APIs utilisées

### 1. Emploi du temps
```
GET /impression_group_shedule_etudiant/{etudiant_id}/{semestre_id}/{annee_id}
```
**Paramètres** :
- `etudiant_id` : Récupéré automatiquement depuis le storage
- `semestre_id` : 1 ou 2
- `annee_id` : Récupéré automatiquement depuis le storage (ex: 4)

**Réponse** : PDF ou Image de l'emploi du temps

### 2. Calendrier d'examens
```
POST /examen/final/calendrier_examen
```

#### Body pour Session Principale (Semestre 1 ou 2) :
```json
{
  "annee_id": 4,
  "etudiant_id": 10356,
  "semestre_id": 1,
  "session_id": 1
}
```

#### Body pour Session Contrôle :
```json
{
  "annee_id": 4,
  "etudiant_id": 6681,
  "session_id": 2
}
```
**Note importante** : Pour la session de contrôle (`session_id: 2`), le `semestre_id` n'est PAS envoyé dans le body.

**Réponse** :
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

**Cas spécial - Calendrier vide** :
```json
{
  "status": 200,
  "errNum": "200",
  "msg": "Surveillance generated successfully",
  "Surveillance": {
    "specialite": null,
    "surveillance": []
  }
}
```
→ Affiche : "Calendrier d'examen non disponible"

---

## 🔄 Flux de navigation

### Home Screen → Emploi du temps
1. Utilisateur clique sur "Semestre 1" ou "Semestre 2"
2. Navigation vers `EmploiDuTempsScreen` avec le `semestreId` approprié
3. Le service récupère automatiquement :
   - `etudiant_id` depuis le storage
   - `annee_id` depuis le storage
4. Appel API avec les bons paramètres
5. Affichage du PDF de l'emploi du temps

### Home Screen → Calendrier d'examens
1. Utilisateur clique sur une des options :
   - "Principale Semestre 1" (semestre=1, session=1)
   - "Principale Semestre 2" (semestre=2, session=1)
   - "Contrôle" (session=2, **sans semestre_id**)
2. Navigation vers `ExaminationScreen` avec les paramètres
3. Le contrôleur récupère automatiquement :
   - `etudiant_id` depuis le storage
   - `annee_id` depuis le storage
4. Construction du body :
   - **Pour Principale** : `{annee_id, etudiant_id, semestre_id, session_id: 1}`
   - **Pour Contrôle** : `{annee_id, etudiant_id, session_id: 2}` (pas de semestre_id)
5. Appel API POST avec le body approprié
6. Affichage du calendrier ou message "non disponible" si vide

---

## 📊 Gestion des cas d'erreur

### Emploi du temps
- **404** : "Emploi du temps non trouvé (404)"
- **Erreur réseau** : "Erreur de connexion"
- **Format invalide** : "Format de réponse invalide"
- **Pas de données** : "Aucun emploi du temps disponible pour ce semestre"

### Calendrier d'examens
- **Surveillance vide** : "Calendrier d'examen non disponible - Aucun examen n'est programmé pour le moment."
- **Erreur API** : Message d'erreur de l'API
- **Erreur réseau** : "Something went wrong"

---

## 🧪 Données utilisées

Les données suivantes sont récupérées automatiquement depuis le storage :
- **etudiant_id** : `user.id_etudiant` ou `user.id`
- **annee_id** : `SharedPreferences.getInt('annee_id')` ou `user.annee_id` ou valeur par défaut
- **Token** : `await AppStorage.getAccessToken()`

---

## ✅ Tests recommandés

1. **Test Semestre 1** :
   - Vérifier que l'API est appelée avec `semestre_id=1`
   - Vérifier l'affichage du PDF

2. **Test Semestre 2** :
   - Vérifier que l'API est appelée avec `semestre_id=2`
   - Vérifier l'affichage du PDF

3. **Test Examen Principale S1** :
   - Vérifier le body avec `semestre_id=1, session_id=1`
   - Vérifier l'affichage du calendrier

4. **Test Examen Principale S2** :
   - Vérifier le body avec `semestre_id=2, session_id=1`

5. **Test Examen Contrôle** :
   - Vérifier le body avec `semestre_id=1, session_id=2`

6. **Test calendrier vide** :
   - Vérifier le message "Calendrier d'examen non disponible"
   - Vérifier le bouton "Actualiser"

---

## 📝 Notes importantes

- L'année universitaire est enregistrée lors du login et récupérée automatiquement
- Chaque instance de `ExaminationController` a un tag unique pour éviter les conflits
- Les logs détaillés facilitent le débogage
- Support des formats PDF et images pour l'emploi du temps
- Gestion gracieuse des cas où les données sont vides

