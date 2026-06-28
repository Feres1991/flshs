# 🔍 DEBUG - Erreur 500 Login

## ❌ Erreur actuelle

```
❌ Erreur lors du login: ApiError: Something went wrong, Code: 500
```

---

## 🎯 ACTIONS À FAIRE MAINTENANT

### 1. Relancez l'application

```bash
flutter run
```

### 2. Cliquez sur Login

Utilisez les identifiants :
- Email : `14072272`
- Password : `14072272`

### 3. Regardez TOUS les logs dans la console

Vous devriez maintenant voir des logs **TRÈS DÉTAILLÉS** comme :

```
🔘 Bouton Login cliqué
📧 Email: 14072272
🔐 Début du login...
📍 Endpoint: https://flshs.scolarite.backcresus-institut.ovh/api/login
📦 Body: {annee_id: 4, API_PASSWORD: 3KbmGc5tZhuDbPtb, compte: 3, email: 14072272, password: 14072272, role: 3}
🌐 API Request: POST https://flshs.scolarite.backcresus-institut.ovh/api/login
📦 Body: {annee_id: 4, API_PASSWORD: 3KbmGc5tZhuDbPtb, compte: 3, email: 14072272, password: 14072272, role: 3}
🔐 Authenticated: false
🔑 Headers: {Content-Type: application/json, Accept: application/json, Accept-Language: en}
📤 Envoi de la requête...
```

**IMPORTANT :** Copiez-moi TOUS les logs depuis "📤 Envoi de la requête..." jusqu'à "❌ Exception inattendue"

---

## 🔍 Problèmes possibles

### Problème A : TimeoutException
Si vous voyez :
```
❌ Exception inattendue: TimeoutException after 0:00:30.000000
```

**Solution :** L'API ne répond pas. Vérifiez :
- Votre connexion internet
- Que l'URL est correcte : `https://flshs.scolarite.backcresus-institut.ovh/api/login`
- Que le serveur est accessible

### Problème B : FormatException
Si vous voyez :
```
❌ FormatException lors du parsing JSON: Unexpected character
```

**Solution :** La réponse n'est pas du JSON valide. Probablement une page d'erreur HTML.

### Problème C : Certificate error
Si vous voyez :
```
❌ HandshakeException: CERTIFICATE_VERIFY_FAILED
```

**Solution :** Problème de certificat SSL. Ajoutez ceci temporairement pour tester :

```dart
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

// Dans main.dart
void main() {
  HttpOverrides.global = MyHttpOverrides();
  runApp(MyApp());
}
```

### Problème D : Headers refusés
Si l'API refuse le Content-Type JSON, modifiez les headers :

```dart
// Dans api_service.dart, ligne 19
static Map<String, String> defaultHeaders = {
  'Content-Type': 'application/x-www-form-urlencoded', // Au lieu de application/json
  'Accept': 'application/json',
  'Accept-Language': Get.locale?.languageCode ?? 'en',
};
```

### Problème E : Body mal formaté
Si l'API attend du x-www-form-urlencoded au lieu de JSON :

Dans `api_service.dart`, méthode `_send`, ligne 43 :

```dart
'POST' => _client.post(url, headers: headers, body: body), // Au lieu de jsonEncode(body)
```

---

## 📋 Checklist de débogage

1. [ ] Relancer l'app
2. [ ] Cliquer sur Login
3. [ ] **COPIER TOUS LES LOGS** de la console
4. [ ] Identifier le type d'exception exact
5. [ ] Appliquer la solution correspondante

---

## 🆘 Envoyez-moi les logs complets

Pour que je puisse vous aider précisément, j'ai besoin de voir :

```
📤 Envoi de la requête...
[LOG ICI]
[LOG ICI]
[LOG ICI]
❌ Exception inattendue: [TYPE] [DETAILS]
❌ Type: [TYPE]
📍 StackTrace: [STACKTRACE]
```

**Copiez TOUT ce bloc et envoyez-le-moi !**

---

## 💡 Test rapide avec curl

Pour vérifier si l'API fonctionne, testez avec curl dans le terminal :

```bash
curl -X POST https://flshs.scolarite.backcresus-institut.ovh/api/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "annee_id": 4,
    "API_PASSWORD": "3KbmGc5tZhuDbPtb",
    "compte": 3,
    "email": "14072272",
    "password": "14072272",
    "role": 3
  }'
```

Si ça fonctionne, vous verrez :
```json
{
  "status": 200,
  "errNum": "200",
  "msg": "ok",
  "user": {...}
}
```

Si ça ne fonctionne pas, vous verrez le message d'erreur exact.

---

**EN ATTENTE DE VOS LOGS COMPLETS ! 📊**

