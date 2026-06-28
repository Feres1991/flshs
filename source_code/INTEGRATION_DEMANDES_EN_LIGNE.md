# 📋 Module Demandes en Ligne

## ✅ Fichiers créés

### 1. **Modèle de données**
- `lib/models/demande.dart` - Modèle de la demande avec statuts et couleurs

### 2. **Service API**
- `lib/services/demande_service.dart` - Service pour interagir avec l'API des demandes
  - `getDemandesList()` - Récupérer la liste des demandes
  - `createDemande()` - Créer une nouvelle demande
  - `cancelDemande()` - Annuler une demande

### 3. **Contrôleur**
- `lib/controllers/demande_controller.dart` - Gestion de l'état et des actions
  - Gestion de la liste observable
  - Opérations CRUD
  - Gestion du chargement

### 4. **Interface utilisateur**
- `lib/screens/demandes/demandes_list_screen.dart` - Écran principal
  - Affichage de la liste des demandes
  - Création de nouvelles demandes
  - Détails et annulation

### 5. **Configuration**
- `lib/utils/end_points.dart` - Endpoints ajoutés :
  - `demandesList` - GET liste des demandes
  - `demandesCreate` - POST créer une demande
  - `demandesCancel` - DELETE annuler une demande

---

## 🎨 Fonctionnalités

### ✅ Affichage de la liste
- **Carte pour chaque demande** avec :
  - Nom de la demande
  - Badge de statut coloré (En attente / Validée / Rejetée)
  - Date de mise à jour
  - Boutons d'action (Détails / Annuler)

### ✅ Statuts des demandes
- **État 0** (En attente) - Orange 🟠
- **État 1** (Validée) - Vert 🟢
- **État 2** (Rejetée) - Rouge 🔴

### ✅ Actions disponibles
1. **Voir les détails** - Dialog avec toutes les informations
2. **Annuler une demande** - Disponible uniquement pour les demandes en attente
3. **Créer une nouvelle demande** - Bouton flottant en bas à droite
4. **Rafraîchir** - Pull-to-refresh

### ✅ Design
- Couleur principale : `#4A90E2` (Bleu)
- Barre de navigation en bas (vert teal)
- Logo Educa.png dans l'AppBar
- Style moderne avec coins arrondis
- Ombres légères
- Animations fluides

---

## 📡 Format de l'API

### Récupération de la liste (POST /demandes/list)

**Requête :**
```json
{
  "id": 10356
}
```

**Réponse :**
```json
{
  "status": 200,
  "errNum": "200",
  "msg": "liste Demandes generated successfully",
  "Demandes": [
    {
      "id": 894,
      "name": "Attestation De Présence",
      "updated": "12/01/2026",
      "state": 1
    }
  ]
}
```

**Note :** L'ID de l'étudiant est automatiquement récupéré depuis les données utilisateur locales (`id_etudiant` ou `id`).

### Création d'une demande (POST /etudiant/demande/add)

**Requête :**
```json
{
  "id": 10356,
  "annee_id": 4,
  "annee": "2026",
  "attestation_id": 1,
  "raison": "test cresus",
  "langue": "Français"
}
```

**Réponse (exemple) :**
```json
{
  "annee": "2026",
  "annee_id": 4,
  "attestation_id": 1,
  "id": 6681,
  "langue": "Français",
  "raison": "test cresus"
}
```

**Paramètres :**
- `id` : ID de l'étudiant (récupéré automatiquement depuis les données locales)
- `annee_id` : ID de l'année universitaire (récupéré automatiquement)
- `annee` : Année actuelle (générée automatiquement)
- `attestation_id` : 1 (fixe pour "Attestation de Présence")
- `raison` : Raison de la demande (saisie par l'utilisateur)
- `langue` : Langue de l'attestation (sélectionnée par l'utilisateur)

**Langues disponibles :**
- Français
- Arabe
- Anglais

### Annulation d'une demande (DELETE /demandes/cancel/:id)
```
DELETE /demandes/cancel/894
```

---

## 🔄 Flux d'utilisation

1. **Accès au module**
   - L'utilisateur clique sur "Demande en ligne" dans le menu profil
   - Redirection vers `DemandesListScreen`

2. **Affichage de la liste**
   - Le contrôleur charge automatiquement les demandes au démarrage
   - Affichage des cartes avec statuts

3. **Créer une nouvelle demande**
   - Clic sur le bouton flottant "Nouvelle demande"
   - Saisie du type et du motif
   - Envoi à l'API
   - Rafraîchissement automatique de la liste

4. **Voir les détails**
   - Clic sur "Détails"
   - Affichage d'un dialog avec toutes les informations

5. **Annuler une demande**
   - Disponible uniquement pour les demandes en attente (state = 0)
   - Confirmation requise
   - Suppression via l'API
   - Rafraîchissement de la liste

---

## 🎯 Navigation

Le menu est maintenant configuré dans `profile_menu.dart` :

```dart
{
  'title': 'Demande en ligne',
  'icon': Icons.computer_outlined,
  'onTap': () => Get.to(() => const DemandesListScreen()),
}
```

---

## 🔧 Personnalisation

### Modifier les couleurs de statut
Dans `lib/models/demande.dart`, méthode `statusColor` :

```dart
Color get statusColor {
  switch (state) {
    case 0: return const Color(0xFFF59E0B); // Orange
    case 1: return const Color(0xFF10B981); // Vert
    case 2: return const Color(0xFFEF4444); // Rouge
    default: return const Color(0xFF6B7280); // Gris
  }
}
```

### Modifier les textes de statut
Dans `lib/models/demande.dart`, méthode `statusText` :

```dart
String get statusText {
  switch (state) {
    case 0: return 'En attente';
    case 1: return 'Validée';
    case 2: return 'Rejetée';
    default: return 'Inconnu';
  }
}
```

---

## 🐛 Gestion des erreurs

Le module gère automatiquement :
- ✅ Erreurs réseau
- ✅ Réponses API invalides
- ✅ Chargements en cours
- ✅ Liste vide
- ✅ Messages d'alerte pour l'utilisateur

---

## 📝 Notes importantes

1. **Authentification** : Le service utilise automatiquement le token JWT via `ApiService()`
2. **Rafraîchissement** : Pull-to-refresh activé sur la liste
3. **État observable** : Utilise GetX pour la réactivité
4. **Navigation** : Barre de navigation statique affichée en bas

---

## ✨ Améliorations possibles

- Ajouter des filtres par statut
- Recherche dans les demandes
- Pagination pour grandes listes
- Upload de documents joints
- Notifications push pour les changements de statut
- Historique détaillé des demandes

