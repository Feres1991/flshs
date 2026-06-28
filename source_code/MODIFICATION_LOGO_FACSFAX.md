# Modification du Logo de l'Application

## Date
8 janvier 2026

## Objectif
Remplacer le logo par défaut par le nouveau logo `facSfax.png` dans toute l'application.

## Modifications effectuées

### 1. ✅ `lib/utils/image.dart`

**Constantes modifiées** :

```dart
// AVANT
const String logoDark = 'assets/images/logo_dark.png';
const String logoLight = 'assets/images/logo_dark.png';

// APRÈS
const String logoDark = 'assets/images/facSfax.png';
const String logoLight = 'assets/images/facSfax.png';
```

**Impact** : Ces constantes sont utilisées dans tout le code via le widget `AppLogo`, donc le changement est global et automatique.

---

## Écrans affectés

### 1. 🖼️ Splash Screen (`lib/screens/splash_screen.dart`)
- Le logo `facSfax.png` s'affiche maintenant au démarrage de l'application
- Fond violet avec le logo blanc centré

**Code actuel** :
```dart
Scaffold(
  backgroundColor: AppColors.primary,
  body: const Center(child: AppLogo(dark: true)),
)
```

### 2. 🏠 Home Screen (`lib/screens/home_screen.dart`)
- Le logo `facSfax.png` s'affiche dans l'AppBar en haut de l'écran d'accueil

**Code actuel** :
```dart
AppBar(
  backgroundColor: AppColors.primary,
  title: const AppLogo(height: 60, width: 125, dark: true),
)
```

### 3. 🔧 Autres écrans utilisant `AppLogo`
Le widget `AppLogo` est réutilisable, donc si d'autres écrans l'utilisent, ils afficheront automatiquement `facSfax.png`.

---

## Widget `AppLogo`

### Fonctionnement
Le widget `AppLogo` (`lib/widgets/app_logo.dart`) :
1. Vérifie d'abord si un logo est configuré dans les settings (backend)
2. Si oui, il affiche le logo distant (avec cache)
3. Sinon, il affiche le logo local via les constantes `logoDark` ou `logoLight`

### Paramètres
```dart
AppLogo(
  dark: true,        // Utilise logoDark si true, logoLight si false
  width: 125,        // Largeur du logo
  height: 60,        // Hauteur du logo
  fit: BoxFit.contain, // Mode d'ajustement
  color: null,       // Couleur optionnelle (filtre)
)
```

---

## Structure des fichiers

```
assets/
└── images/
    ├── app_icon.png           // Icône de l'app
    ├── avatar_placeholder.png // Avatar par défaut
    ├── facSfax.png           ⭐ NOUVEAU LOGO (utilisé)
    ├── logo_dark.png          // Ancien logo (non utilisé)
    └── logo_light.png         // Ancien logo (non utilisé)
```

---

## Configuration dans `pubspec.yaml`

Le dossier des images est déjà déclaré :

```yaml
flutter:
  assets:
    - assets/images/
    - assets/icons/
```

Aucune modification nécessaire dans `pubspec.yaml`.

---

## Test de la modification

Pour vérifier que le nouveau logo s'affiche correctement :

### 1. Splash Screen
```bash
flutter run
```
- ✅ Au démarrage, le logo `facSfax.png` doit s'afficher sur fond violet
- ✅ Le logo reste visible pendant le chargement

### 2. Home Screen
- ✅ Se connecter avec un compte étudiant
- ✅ L'écran d'accueil affiche le logo `facSfax.png` dans l'AppBar en haut

### 3. Vérification visuelle
- ✅ Le logo doit être clair et lisible
- ✅ Les proportions doivent être correctes (125x60 dans l'AppBar)
- ✅ Pas de déformation ou pixellisation

---

## Résultat attendu

### Splash Screen
```
┌─────────────────────────────────┐
│                                 │
│                                 │
│         [facSfax.png]          │
│            (Logo)               │
│                                 │
│                                 │
│     (Fond violet/primary)       │
│                                 │
└─────────────────────────────────┘
```

### Home Screen - AppBar
```
┌─────────────────────────────────┐
│  [facSfax.png]            🔔    │
│  (125x60)                       │
├─────────────────────────────────┤
│  [Routine] [Calendrier] [Exam]  │
│  ...                            │
```

---

## Recommandations

### 📐 Dimensions du logo
Le logo `facSfax.png` devrait idéalement avoir :
- **Format** : PNG avec fond transparent
- **Taille recommandée** : 250x120 pixels (ou ratio similaire)
- **Poids** : < 100 KB pour des performances optimales

### 🎨 Variantes
Si vous avez besoin de logos différents pour le mode clair/sombre :
```dart
const String logoDark = 'assets/images/facSfax_dark.png';  // Pour fond sombre
const String logoLight = 'assets/images/facSfax_light.png'; // Pour fond clair
```

### 🔄 Logo dynamique depuis le backend
Le widget `AppLogo` supporte déjà les logos distants. Si vous configurez un logo dans les settings du backend, il sera automatiquement utilisé à la place du logo local.

---

## Notes techniques

### Cache du logo
- Le widget utilise `CachedNetworkImage` pour les logos distants
- Les logos locaux sont chargés via `Image.asset()` ou `SvgPicture.asset()`
- Aucun cache n'est nécessaire pour les logos locaux (ils sont dans l'APK)

### Format supporté
- ✅ PNG
- ✅ JPG/JPEG
- ✅ SVG (via `flutter_svg`)
- ✅ WEBP

### Hot Reload
Après modification des constantes :
- `r` dans le terminal Flutter (hot reload) ✅
- Pas besoin de restart complet

---

## Fichiers modifiés

```
lib/
└── utils/
    └── image.dart    ✅ Modifié (constantes logoDark et logoLight)

assets/
└── images/
    └── facSfax.png   ✅ Nouveau logo ajouté
```

---

## Conclusion

✅ Le logo `facSfax.png` est maintenant utilisé dans toute l'application.

Les écrans **Splash** et **Home** affichent automatiquement le nouveau logo grâce au widget `AppLogo` qui utilise les constantes `logoDark` et `logoLight`.

Aucune autre modification n'est nécessaire ! 🎉

