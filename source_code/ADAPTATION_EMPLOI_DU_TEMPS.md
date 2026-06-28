# 📚 Adaptation de ClassRoutineScreen pour l'API Backend

## ✅ Modifications effectuées

### 1️⃣ `lib/utils/end_points.dart`
✅ Ajout de l'endpoint emploi

```dart
static const String emploiByEtudiant = '$baseUrl/emploi/get_emploi_by_etudiant';
```

### 2️⃣ `lib/features/class_routine/class_routine_controller.dart`
✅ Adaptation complète pour utiliser votre API

**Changements principaux :**
- Import de `dart:convert` et `app_storage.dart`
- Ajout de `semestreId` (observable)
- Récupération automatique de `etudiant_id` et `annee_id` depuis les données utilisateur
- Appel POST avec body : `{annee_id, etudiant_id, semestre_id}`
- Logs détaillés pour le débogage
- Gestion flexible du format de réponse

---

## 🔧 Configuration requise

### Paramètres envoyés à l'API :

```dart
{
  "annee_id": 4,           // Récupéré automatiquement depuis user.annee_id
  "etudiant_id": 10356,    // Récupéré automatiquement depuis user.id_etudiant
  "semestre_id": 1         // Valeur par défaut : 1 (modifiable)
}
```

---

## 📊 Format de réponse attendu

⚠️ **IMPORTANT** : Vous devez me fournir un exemple du résultat de l'API pour que je puisse adapter le modèle `ClassScheduleModel`.

### Format supposé (à adapter) :

```json
{
  "status": 200,
  "errNum": "200",
  "msg": "ok",
  "emploi": [
    {
      "id": 1,
      "day": "Monday",          // ou "Lundi" ou "lundi"
      "subject": "Mathématiques",
      "teacher": "M. Dupont",
      "room": "Salle 101",
      "start": "08:00:00",      // ou "08:00"
      "end": "10:00:00"         // ou "10:00"
    },
    {
      "id": 2,
      "day": "Monday",
      "subject": "Physique",
      ...
    }
  ]
}
```

### OU peut-être :

```json
{
  "status": 200,
  "data": [
    {
      "jour": "Lundi",
      "matiere": "Mathématiques",
      "professeur": "M. Dupont",
      "salle": "101",
      "heure_debut": "08:00",
      "heure_fin": "10:00"
    }
  ]
}
```

---

## 🔍 Adaptation du modèle

### Si le format de l'API est différent, modifiez `class_schedule_model.dart` :

```dart
factory ClassScheduleModel.fromJson(Map<String, dynamic> json) {
  return ClassScheduleModel(
    id: json['id'] ?? 0,
    
    // Adapter selon votre API :
    day: json['day'] ?? json['jour'] ?? json['weekday'] ?? '',
    subject: json['subject'] ?? json['matiere'] ?? json['course'] ?? '',
    teacher: json['teacher'] ?? json['professeur'] ?? json['enseignant'] ?? '',
    room: json['room'] ?? json['salle'] ?? json['classroom'] ?? '',
    start: json['start'] ?? json['heure_debut'] ?? json['start_time'] ?? '',
    end: json['end'] ?? json['heure_fin'] ?? json['end_time'] ?? '',
  );
}
```

---

## 🧪 Test et débogage

### 1. Lancez l'application
```bash
flutter run
```

### 2. Allez dans ClassRoutineScreen

### 3. Regardez les logs dans la console

Vous verrez :

```
📚 Chargement de l'emploi du temps...
👤 Récupération emploi pour:
   - Étudiant ID: 10356
   - Année ID: 4
   - Semestre ID: 1
🌐 API Request: POST https://flshs.scolarite.backcresus-institut.ovh/api/emploi/get_emploi_by_etudiant
📦 Body: {annee_id: 4, etudiant_id: 10356, semestre_id: 1}
📥 Response Status: 200
📥 Response Body: {...}
📊 Nombre de cours trouvés: 15
✅ Emploi du temps chargé avec succès
```

### 4. Si erreur, copiez les logs et envoyez-les moi

---

## 🔧 Problèmes courants et solutions

### ❌ "Aucun cours trouvé" mais l'API renvoie des données

**Cause** : Le format de réponse n'est pas celui attendu

**Solution** : Dans `class_routine_controller.dart`, ligne 70-81, adaptez :

```dart
// Essayez différentes clés
if (data['emploi'] != null) {
  schedulesList = data['emploi'];
} else if (data['schedule'] != null) {
  schedulesList = data['schedule'];
} else if (data['cours'] != null) {
  schedulesList = data['cours'];
}
```

### ❌ "Erreur lors du parsing"

**Cause** : Les noms des champs ne correspondent pas

**Solution** : Adaptez `ClassScheduleModel.fromJson()` selon votre format exact

### ❌ Les jours ne correspondent pas

**Cause** : L'API renvoie "Lundi" mais le code cherche "Monday"

**Solution** : Ajoutez une méthode de conversion dans le controller :

```dart
String _convertDayName(String day) {
  const mapping = {
    'Lundi': 'Monday',
    'Mardi': 'Tuesday',
    'Mercredi': 'Wednesday',
    'Jeudi': 'Thursday',
    'Vendredi': 'Friday',
    'Samedi': 'Saturday',
    'Dimanche': 'Sunday',
  };
  return mapping[day] ?? day;
}

// Puis dans fromJson :
day: _convertDayName(json['jour'] ?? json['day'] ?? ''),
```

---

## 💡 Changement de semestre

Si vous voulez permettre à l'utilisateur de changer de semestre :

### Option 1 : Ajouter un dropdown dans l'AppBar

```dart
// Dans class_routine_screen.dart, AppBar actions:
actions: [
  Obx(() => DropdownButton<int>(
    value: controller.semestreId,
    items: [
      DropdownMenuItem(value: 1, child: Text('Semestre 1')),
      DropdownMenuItem(value: 2, child: Text('Semestre 2')),
    ],
    onChanged: (value) {
      if (value != null) {
        controller.semestreId = value;
        controller.fetchClassRoutine();
      }
    },
  )),
],
```

---

## 📋 TODO - URGENT

### ⚠️ Je dois adapter le code selon le format EXACT de votre API

**Envoyez-moi un exemple complet du résultat de l'API :**

```bash
# Testez avec curl ou Postman
POST https://flshs.scolarite.backcresus-institut.ovh/api/emploi/get_emploi_by_etudiant
Headers:
  Authorization: Bearer <votre_token>
  Content-Type: application/json
Body:
{
  "annee_id": 4,
  "etudiant_id": 10356,
  "semestre_id": 1
}
```

**Copiez-moi la réponse JSON complète !**

Avec ça, je pourrai :
1. ✅ Adapter parfaitement `ClassScheduleModel.fromJson()`
2. ✅ Gérer le format exact de la réponse
3. ✅ Mapper correctement les noms de jours (français/anglais)
4. ✅ Gérer les heures (format 24h ou 12h)

---

## ✅ Ce qui fonctionne déjà

- ✅ Récupération automatique de `etudiant_id` et `annee_id`
- ✅ Appel POST à votre API avec les bons paramètres
- ✅ Gestion du token automatique
- ✅ Logs détaillés pour le débogage
- ✅ Gestion des erreurs
- ✅ Sélection de date/jour
- ✅ Filtrage par jour de la semaine

---

## 🎯 Prochaine étape

**TESTEZ et envoyez-moi :**
1. Les logs complets de la console
2. Un exemple de la réponse JSON de l'API

Je finaliserai l'adaptation ! 🚀

---

**Date** : 5 janvier 2026  
**Statut** : ⏳ **EN ATTENTE DU FORMAT API EXACT**

