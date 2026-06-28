# 🔍 DÉBOGAGE - Erreur 404 sur etudiant/get_by_id

## ❌ Problème actuel

L'app affiche une erreur 404 alors que Postman fonctionne avec status 200.

### Logs de l'erreur :
```
📥 Response Status: 404
📥 Response Body: {
    "message": "",
    "exception": "Symfony\\Component\\HttpKernel\\Exception\\NotFoundHttpException",
    ...
}
```

### Ce qui fonctionne dans Postman :
```
POST https://flshs.scolarite.backcresus-institut.ovh/api/etudiant/get_by_id
Body: { "annee_id": 4, "id": 10356 }
→ Status 200 ✅
```

---

## 🔍 Causes possibles

### 1. Confusion dans les logs
Les logs montrent un appel à `/emploi/get_emploi_by_etudiant` qui donne 404. 
Ce n'est PAS l'appel de `loadUser()` mais celui de `ClassRoutineController`.

### 2. URL mal construite
Possibilité que l'URL soit mal construite dans l'app.

### 3. Headers différents
Postman et l'app peuvent envoyer des headers différents.

### 4. Token invalide/expiré
Le token envoyé par l'app pourrait être invalide.

---

## ✅ Solution proposée

### Test 1 : Vérifier l'URL exacte appelée

Ajoutez ce log temporaire dans `loadUser()` :

```dart
print('🔗 URL complète: ${EndPoints.etudiantById}');
print('📦 Body exact: $body');
```

### Test 2 : Tester sans authentification

Essayez temporairement avec `authenticated: false` :

```dart
final res = await ApiService().publicRequest(
  EndPoints.etudiantById,
  method: 'POST',
  body: body,
);
```

### Test 3 : Vérifier le token

```dart
print('🔑 Token: ${token?.substring(0, 20)}...'); // Premiers 20 caractères
```

---

## 📋 Actions à faire MAINTENANT

### 1. Confirmez l'erreur

Est-ce que l'erreur 404 vient bien de `loadUser()` ou d'un autre appel ?

Cherchez dans les logs :
```
📤 Appel API etudiant/get_by_id...
```

Si vous NE voyez PAS ce log, alors l'erreur 404 ne vient PAS de `loadUser()`.

### 2. Testez l'endpoint directement

Ajoutez ce bouton de test temporaire dans votre app :

```dart
ElevatedButton(
  onPressed: () async {
    try {
      final res = await ApiService().request(
        'https://flshs.scolarite.backcresus-institut.ovh/api/etudiant/get_by_id',
        method: 'POST',
        body: {'annee_id': 4, 'id': 10356},
      );
      print('✅ Test OK: ${res.success}');
      print('📦 Data: ${res.data}');
    } catch (e) {
      print('❌ Test Error: $e');
    }
  },
  child: Text('Test API etudiant/get_by_id'),
)
```

---

## 🔧 Correction préventive

Je vais quand même améliorer la méthode `loadUser()` pour mieux gérer les erreurs.

