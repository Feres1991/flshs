# Désactivation de l'API app/slider

## Problème
L'API `GET /api/app/slider` retournait une erreur **404 Not Found** car cette route n'existe pas dans le backend Laravel.

```
API Request: GET https://flshs.scolarite.backcresus-institut.ovh/api/app/slider
Response Status: 404
Exception: Symfony\Component\HttpKernel\Exception\NotFoundHttpException
```

## Solution
L'appel à cette API a été **désactivé** dans le `OnboardingController`.

### Fichiers modifiés

#### `lib/features/onboarding/onboarding_controller.dart`
- ✅ **Suppression des imports inutilisés** : `ApiService`, `Alert`, `ApiError`, `EndPoints`, `Strings`
- ✅ **Désactivation de `fetchSliders()`** dans `onInit()` 
- ✅ **Ajout de `_initWithoutSliders()`** qui initialise le contrôleur sans appel API
- ✅ **Code de `fetchSliders()` commenté** pour une réactivation future si l'API est ajoutée au backend

### Comportement actuel
1. Au démarrage de l'application :
   - Le logo s'affiche pendant 500ms
   - `_sliders` reste vide
   - L'écran d'onboarding détecte que `sliders.isEmpty` est vrai
   - **Redirection automatique vers l'écran de login**

2. Plus d'erreur 404 dans les logs

### Si vous ajoutez l'API plus tard
Pour réactiver l'onboarding avec des slides :

1. **Dans le backend Laravel**, créez la route :
```php
// routes/api.php
Route::get('app/slider', [SliderController::class, 'index']);
```

2. **Dans le contrôleur Flutter**, décommentez le code :
```dart
@override
void onInit() {
  super.onInit();
  fetchSliders(); // ← Décommenter cette ligne
  // _initWithoutSliders(); // ← Commenter celle-ci
}

// Décommentez aussi le code dans fetchSliders()
```

3. **Réimportez les dépendances** nécessaires si besoin.

## Date de modification
- **8 janvier 2026** : Désactivation de l'API app/slider

