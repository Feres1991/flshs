# 📅 Intégration du Calendrier

## ✅ Fichiers créés

1. **`lib/services/calendar_service.dart`** - Service pour récupérer l'image du calendrier
2. **`lib/screens/calendar/calendar_screen.dart`** - Écran d'affichage du calendrier

---

## 🎯 Comment l'intégrer dans votre application

### Option 1 : Ajouter dans le menu principal (BottomNavScreen)

Si vous avez un menu de navigation en bas, ajoutez une nouvelle entrée pour le calendrier.

### Option 2 : Ajouter un bouton dans HomeworkScreen

Ajoutez un bouton dans l'AppBar du HomeworkScreen :

```dart
// Dans homework_screen.dart, méthode _buildHeader

Widget _buildHeader(BuildContext context, HomeworkController controller) {
  return AppBar(
    automaticallyImplyLeading: true,
    backgroundColor: Colors.white,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    title: Text(AppText.homework, style: AppStyles.bodyText),
    actions: [
      // NOUVEAU: Bouton Calendrier
      IconButton(
        icon: Icon(Icons.calendar_month, color: AppColors.primary),
        onPressed: () => Get.to(() => const CalendarScreen()),
        tooltip: 'Voir mon calendrier',
      ),
      
      // Dropdown existant
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: DropdownButtonHideUnderline(
          child: Obx(() => DropdownButton<HomeworkStatus?>(
                value: controller.selectedStatus,
                dropdownColor: Colors.white,
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                style: AppStyles.smallText.copyWith(color: AppColors.primary),
                onChanged: controller.onStatusChanged,
                items: [
                  DropdownMenuItem(value: null, child: Text(AppText.allStatus)),
                  ...HomeworkStatus.values.where((e) => e != HomeworkStatus.unknown).map((status) => DropdownMenuItem(value: status, child: Text(status.label))),
                ],
              )),
        ),
      ),
    ],
  );
}
```

### Option 3 : Ajouter dans un menu latéral (Drawer)

Si vous avez un Drawer, ajoutez :

```dart
ListTile(
  leading: Icon(Icons.calendar_month),
  title: Text('Mon Calendrier'),
  onTap: () {
    Navigator.pop(context); // Fermer le drawer
    Get.to(() => const CalendarScreen());
  },
),
```

---

## 📋 Import nécessaire

Dans le fichier où vous ajoutez le bouton, n'oubliez pas d'importer :

```dart
import 'package:my_school/screens/calendar/calendar_screen.dart';
```

---

## 🔧 Fonctionnalités du CalendarScreen

### ✅ Ce qui fonctionne :

1. **Chargement automatique** du calendrier à l'ouverture
2. **Zoom et pan** sur l'image (pincer pour zoomer)
3. **Bouton refresh** pour recharger le calendrier
4. **Gestion des erreurs** avec messages clairs
5. **Loading state** pendant le chargement
6. **Récupération automatique** des infos de l'étudiant connecté

### 📊 États gérés :

- ⏳ **Loading** : Affiche un spinner
- ✅ **Success** : Affiche l'image du calendrier
- ❌ **Error** : Affiche un message d'erreur avec bouton "Réessayer"
- 📭 **Empty** : Affiche "Aucun calendrier disponible"

---

## 🔑 Comment ça fonctionne

### 1. Récupération automatique des données utilisateur

Le service récupère automatiquement :
- `id_etudiant` (ex: 6681)
- `niveau_id` (ex: 1)
- `annee_id` (ex: 4)

Depuis les données de l'utilisateur connecté sauvegardées.

### 2. Appel à l'API

L'URL construite sera :
```
https://flshs.scolarite.backcresus-institut.ovh/api/impression_group_shedule_etudiant/6681/1/4
```

### 3. Affichage de l'image

L'image est téléchargée et affichée dans un `InteractiveViewer` qui permet :
- Zoom (pincer avec 2 doigts)
- Pan (déplacer l'image)
- Double-tap pour zoomer

---

## 🧪 Test

### 1. Ajoutez le bouton dans HomeworkScreen

```dart
// Dans homework_screen.dart, ligne 51
import 'package:my_school/screens/calendar/calendar_screen.dart';

// Dans _buildHeader, ajoutez avant le Padding du Dropdown:
IconButton(
  icon: Icon(Icons.calendar_month, color: AppColors.primary),
  onPressed: () => Get.to(() => const CalendarScreen()),
  tooltip: 'Voir mon calendrier',
),
```

### 2. Lancez l'application

```bash
flutter run
```

### 3. Testez

1. Allez dans l'écran Homework
2. Cliquez sur l'icône calendrier (📅) dans l'AppBar
3. Le calendrier devrait se charger et s'afficher

---

## 🔍 Débogage

Si le calendrier ne s'affiche pas, regardez les logs :

```
📅 Récupération du calendrier depuis: https://...
👤 Récupération du calendrier pour:
   - Student ID: 6681
   - Niveau ID: 1
   - Année ID: 4
📥 Status code: 200
📥 Content-Type: image/png
✅ Image récupérée avec succès (12345 bytes)
```

### Problèmes courants :

#### ❌ "Impossible de récupérer le calendrier (Code: 401)"
➡️ Token expiré ou invalide. Reconnectez-vous.

#### ❌ "Format de réponse invalide"
➡️ L'API ne renvoie pas une image. Vérifiez l'URL.

#### ❌ "Utilisateur non connecté"
➡️ L'utilisateur n'est pas authentifié.

#### ❌ "Erreur de connexion"
➡️ Problème réseau ou serveur inaccessible.

---

## 📱 Exemple d'utilisation

### Code complet pour ajouter le bouton dans HomeworkScreen :

```dart
// 1. Import en haut du fichier
import 'package:my_school/screens/calendar/calendar_screen.dart';

// 2. Modifier _buildHeader
Widget _buildHeader(BuildContext context, HomeworkController controller) {
  return AppBar(
    automaticallyImplyLeading: true,
    backgroundColor: Colors.white,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    title: Text(AppText.homework, style: AppStyles.bodyText),
    actions: [
      // NOUVEAU: Bouton Calendrier
      IconButton(
        icon: Icon(Icons.calendar_month, color: AppColors.primary),
        onPressed: () => Get.to(() => const CalendarScreen()),
        tooltip: 'Voir mon calendrier',
      ),
      
      // Dropdown existant
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: DropdownButtonHideUnderline(
          child: Obx(() => DropdownButton<HomeworkStatus?>(
                value: controller.selectedStatus,
                dropdownColor: Colors.white,
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                style: AppStyles.smallText.copyWith(color: AppColors.primary),
                onChanged: controller.onStatusChanged,
                items: [
                  DropdownMenuItem(value: null, child: Text(AppText.allStatus)),
                  ...HomeworkStatus.values.where((e) => e != HomeworkStatus.unknown).map((status) => DropdownMenuItem(value: status, child: Text(status.label))),
                ],
              )),
        ),
      ),
    ],
  );
}
```

---

## ✨ Améliorations possibles

### 1. Télécharger l'image

Ajoutez un bouton de téléchargement :

```dart
IconButton(
  icon: const Icon(Icons.download),
  onPressed: () async {
    // Sauvegarder l'image dans la galerie
  },
)
```

### 2. Partager le calendrier

```dart
IconButton(
  icon: const Icon(Icons.share),
  onPressed: () async {
    // Partager l'image via Share
  },
)
```

### 3. Ajouter un filtre par semaine/mois

Permettre de sélectionner différentes périodes si l'API le supporte.

---

## 🎊 C'est prêt !

Le calendrier est maintenant intégré dans votre application !

**Ajoutez simplement le bouton dans HomeworkScreen et testez !** 📅✨

---

**Date** : 5 janvier 2026  
**Statut** : ✅ **PRÊT À UTILISER**

