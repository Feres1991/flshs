# 📊 Module Résultats d'Examens

## ✅ Fichiers créés

### 1. **Écran d'affichage**
- `lib/screens/resultats/resultats_screen.dart` - Écran pour afficher et télécharger les résultats

### 2. **Contrôleur**
- `lib/controllers/resultats_controller.dart` - Gestion du chargement et téléchargement des résultats

### 3. **Configuration**
- `lib/utils/end_points.dart` - Endpoint ajouté :
  - `resultatsPDF(etudiantId, semestreId, anneeId)` - URL dynamique pour le PDF des résultats

---

## 🎯 Fonctionnalités

### ✅ Affichage des résultats
- **Écran dédié** pour chaque semestre
- **Logo Educa.png** dans l'AppBar
- **Image de fond** Educa.png
- **Barre de navigation** en bas

### ✅ Téléchargement du PDF
- **Bouton de téléchargement** avec icône
- **Ouverture** du PDF dans l'application externe
- **Messages d'alerte** pour succès/erreur

---

## 📡 Format de l'API

### Endpoint des résultats

**URL Pattern :**
```
https://flshs.scolarite.backcresus-institut.ovh/api/impression_group_shedule_etudiant/{etudiant_id}/{semestre_id}/{annee_id}
```

**Exemples :**
- Semestre 1 : `https://flshs.scolarite.backcresus-institut.ovh/api/impression_group_shedule_etudiant/6681/1/4`
- Semestre 2 : `https://flshs.scolarite.backcresus-institut.ovh/api/impression_group_shedule_etudiant/6681/2/4`

**Paramètres automatiques :**
- `etudiant_id` : Récupéré depuis les données utilisateur locales
- `annee_id` : Récupéré depuis les données utilisateur locales
- `semestre_id` : Passé en paramètre (1 ou 2)

---

## 🔄 Flux d'utilisation

1. **Accès au module**
   - L'utilisateur clique sur "Principale Semestre 1" ou "Principale Semestre 2" dans la section "Résultat" du HomeScreen
   - Redirection vers `ResultatsScreen` avec le `semestreId` approprié

2. **Chargement des résultats**
   - Le contrôleur récupère automatiquement :
     - L'ID de l'étudiant
     - L'ID de l'année universitaire
   - Construction de l'URL du PDF

3. **Affichage**
   - Si le PDF est disponible : Affichage d'un bouton "Télécharger le PDF"
   - Si aucun résultat : Message "Aucun résultat disponible"

4. **Téléchargement**
   - Clic sur le bouton "Télécharger le PDF"
   - Ouverture du PDF dans l'application externe (navigateur ou lecteur PDF)
   - Message de confirmation

---

## 🎨 Interface utilisateur

### Écran des résultats :
- **AppBar** : Titre dynamique + Logo Educa.png
- **Background** : Image Educa.png en fond
- **État vide** : Icône + Message informatif
- **État chargé** : Carte avec icône PDF + Bouton de téléchargement
- **Bottom Nav** : Barre de navigation avec icône "Résultats" sélectionnée

### Design :
- Couleur principale : `#4A90E2` (Bleu)
- Carte blanche avec ombre
- Bouton bleu avec icône de téléchargement
- Coins arrondis (12-15px)

---

## 🔧 Navigation

Dans `home_screen.dart`, la section Résultat est configurée :

```dart
_buildSection(
  title: 'Résultat',
  color: Color(0xFF2196F3),
  items: [
    _SectionItem(
      title: 'Principale\nSemestre 1',
      icon: Icons.assessment,
      onTap: () => Get.to(() => ResultatsScreen(
        semestreId: 1,
        title: 'Résultats Semestre 1',
      )),
    ),
    _SectionItem(
      title: 'Principale\nSemestre 2',
      icon: Icons.assessment,
      onTap: () => Get.to(() => ResultatsScreen(
        semestreId: 2,
        title: 'Résultats Semestre 2',
      )),
    ),
  ],
),
```

---

## 📝 Logs de débogage

Lors du chargement des résultats, vous verrez dans la console :
```
📊 Chargement des résultats...
👤 ID Étudiant: 6681
📅 Année ID: 4
📚 Semestre ID: 1
✅ URL du PDF: https://flshs.scolarite.backcresus-institut.ovh/api/impression_group_shedule_etudiant/6681/1/4
```

Lors du téléchargement :
```
📥 Téléchargement du PDF: https://...
```

---

## 🐛 Gestion des erreurs

Le module gère automatiquement :
- ✅ Utilisateur non connecté
- ✅ Données manquantes
- ✅ Erreur de chargement
- ✅ Impossible d'ouvrir le PDF
- ✅ Messages d'alerte pour l'utilisateur

---

## ✨ Notes importantes

1. Le PDF est ouvert dans une application externe (navigateur ou lecteur PDF)
2. Le package `url_launcher` est utilisé pour ouvrir les liens externes
3. Les paramètres `etudiant_id` et `annee_id` sont automatiquement récupérés
4. Le bouton "Contrôle" affiche un message d'information pour l'instant

---

## 🚀 Améliorations futures possibles

- Afficher le PDF directement dans l'application (avec un viewer)
- Télécharger et sauvegarder le PDF localement
- Partager le PDF via d'autres applications
- Afficher un historique des résultats
- Notifications pour nouveaux résultats disponibles

