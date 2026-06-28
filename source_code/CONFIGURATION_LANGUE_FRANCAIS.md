# Configuration de la langue par défaut : Français

## Date
8 janvier 2026

## Objectif
Configurer le **français** comme langue par défaut dans toute l'application Flutter.

## Modifications effectuées

### 1. ✅ `lib/main.dart`
**Ligne modifiée** : `fallbackLocale`

```dart
// AVANT
fallbackLocale: const Locale('en'),

// APRÈS
fallbackLocale: const Locale('fr'),
```

**Impact** : Si aucune langue n'est sauvegardée ou si la traduction est manquante, l'application utilisera le français comme langue de secours.

---

### 2. ✅ `lib/services/api_service.dart`
**Ligne modifiée** : Header `Accept-Language`

```dart
// AVANT
'Accept-Language': Get.locale?.languageCode ?? 'en',

// APRÈS
'Accept-Language': Get.locale?.languageCode ?? 'fr',
```

**Impact** : Toutes les requêtes API enverront `Accept-Language: fr` par défaut si aucune langue n'est configurée.

---

### 3. ✅ `lib/screens/profile/profile_details_screen.dart`
**Ligne modifiée** : Variable `currentLangCode`

```dart
// AVANT
final String currentLangCode = Get.locale?.languageCode ?? 'en';

// APRÈS
final String currentLangCode = Get.locale?.languageCode ?? 'fr';
```

**Impact** : L'écran de profil affichera la langue française comme sélectionnée par défaut.

---

### 4. ✅ `lib/services/translation_service.dart`
**Aucune modification nécessaire** ✔️

Ce fichier était déjà configuré correctement avec :
- Locale initiale : `const Locale('fr')`
- Fallback dans `loadTranslations()` : `languageCode ?? savedLanguage ?? 'fr'`

---

## Résumé du flux de langue

### Au démarrage de l'application

1. **main.dart** appelle `translationService.loadTranslations()`
2. **TranslationService** vérifie :
   - Y a-t-il une langue sauvegardée dans SharedPreferences ?
     - ✅ **Oui** → Charger cette langue
     - ❌ **Non** → Utiliser `'fr'` par défaut
3. **GetX** met à jour la locale globale
4. Si une traduction est manquante → Utiliser `fallbackLocale: Locale('fr')`

### Ordre de priorité

```
1. Paramètre explicite (languageCode)
   ↓
2. Langue sauvegardée (SharedPreferences)
   ↓
3. Langue par défaut : 'fr'
```

---

## Configuration actuelle

| Composant | Langue par défaut | Statut |
|-----------|-------------------|--------|
| TranslationService (locale initiale) | **fr** 🇫🇷 | ✅ |
| main.dart (fallbackLocale) | **fr** 🇫🇷 | ✅ |
| api_service.dart (Accept-Language) | **fr** 🇫🇷 | ✅ |
| profile_details_screen.dart | **fr** 🇫🇷 | ✅ |

---

## Langues disponibles

L'application supporte 3 langues :

```dart
static List<Map<String, dynamic>> languages = [
  {'name': 'English', 'code': 'en'},    // Anglais
  {'name': 'Français', 'code': 'fr'},   // Français ⭐ (Par défaut)
  {'name': 'العربية', 'code': 'ar'},     // Arabe
];
```

---

## Traductions disponibles

### Français (par défaut)
- ✅ 30+ clés de traduction
- ✅ Interface complète en français
- ✅ Jours de la semaine en français
- ✅ Messages d'erreur en français

### Anglais
- ✅ 30+ clés de traduction
- ✅ Interface complète en anglais

### Arabe
- ✅ 30+ clés de traduction
- ✅ Interface complète en arabe
- ✅ Support RTL (Right-to-Left)

---

## Test de la configuration

### Pour vérifier que le français est bien la langue par défaut :

1. **Supprimer les données de l'application** (pour réinitialiser la langue sauvegardée)
   ```bash
   flutter clean
   flutter run
   ```

2. **Vérifier l'interface au démarrage**
   - Les textes doivent être en français
   - Le titre de l'app doit être "Mon École"
   - Le menu doit afficher "Accueil", "Profil", etc.

3. **Vérifier les logs**
   ```
   ✅ Langue chargée: fr
   ```

4. **Vérifier les requêtes API**
   - Header `Accept-Language` doit être `fr`

---

## Changement de langue par l'utilisateur

L'utilisateur peut toujours changer la langue dans l'application via :
- **Écran Profil** → Sélecteur de langue
- Le choix est sauvegardé dans SharedPreferences
- La langue sélectionnée persiste entre les sessions

---

## Notes

### Pourquoi 'fr' et pas 'fr_FR' ?
- GetX utilise des codes de langue ISO 639-1 (2 lettres)
- Format : `Locale('fr')` ou `Locale('fr', 'FR')`
- Pour la simplicité, nous utilisons le code court `'fr'`

### Quid du RTL pour l'arabe ?
- Flutter gère automatiquement le RTL pour `Locale('ar')`
- Aucune configuration supplémentaire nécessaire

---

## Fichiers impliqués

```
lib/
├── main.dart                                  ✅ Modifié
├── services/
│   ├── api_service.dart                       ✅ Modifié
│   └── translation_service.dart               ✔️ Déjà correct
└── screens/
    └── profile/
        └── profile_details_screen.dart        ✅ Modifié
```

---

## Conclusion

✅ **Le français est désormais la langue par défaut** dans toute l'application.

Tous les composants (interface, API, traductions) utilisent le français comme fallback si aucune langue n'est configurée explicitement.

