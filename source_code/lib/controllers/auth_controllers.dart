import 'dart:convert';
import 'package:get/get.dart';
import 'package:my_school/models/user.dart';
import 'package:my_school/screens/bottom_nav_screen.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class AuthController extends GetxController {
  // User? user;
  final Rxn<User> _user = Rxn<User>();

  User? get user => _user.value;

  set user(User? value) => _user.value = value;

  void clearUser() => _user.value = null;

  bool get isLoggedIn => _user.value != null;

  static String? token;
  final RxBool _isLoading = false.obs;

  bool get isLoading => _isLoading.value;
  set isLoading(bool value) => _isLoading.value = value;

  Future<void> login(String email, String password, int anneeId) => loginUser(
        EndPoints.login,
        body: {
          'annee_id': anneeId,
          'API_PASSWORD': EndPoints.apiPassword,
          'compte': EndPoints.compte,
          'email': email,
          'password': password,
          'role': EndPoints.role,
        },
        anneeId: anneeId,
      );

  Future<void> loginWithPhone(String mobile, String otp) => loginUser(
        EndPoints.loginWithPhone,
        body: {'mobile': mobile, 'otp': otp},
        anneeId: EndPoints.anneeId, // Utiliser l'année par défaut pour le login par téléphone
      );
Future<void> loginUser(String endpoint, {required Map<String, dynamic> body, required int anneeId}) async {
  isLoading = true;

  print('🔐 Début du login...');
  print('📍 Endpoint: $endpoint');
  print('📦 Body: $body');
  print('📅 Année universitaire ID: $anneeId');

  try {
    print('📤 Envoi de la requête API...');
    final res = await ApiService().publicRequest(endpoint, method: 'POST', body: body);

    print('📥 Réponse reçue: ${res.success}');
    print('📥 Message: ${res.message}');
    print('📥 Data: ${res.data}');

    if (!res.success) {
      print('❌ Échec de connexion: ${res.message}');
      throw Exception(res.message ?? AppText.loginFailed);
    }

    final data = res.data;

    // Vérifier que la réponse contient les données utilisateur
    if (data['user'] == null) {
      print('❌ Pas de données utilisateur dans la réponse');
      throw ApiError('Invalid login response: user data missing');
    }

    if (data['user']['api_token'] == null) {
      print('❌ Pas de token dans la réponse');
      throw ApiError('Invalid login response: api_token missing');
    }

    final userData = data['user'];
    print('✅ Données utilisateur récupérées: ${userData['name']}');

    // Enregistrer le token (api_token au lieu de access_token)
    print('💾 Sauvegarde du token...');
    await AppStorage.saveAccessToken(userData['api_token']);
    print('✅ Token sauvegardé');

    // Enregistrer l'année universitaire
    print('💾 Sauvegarde de l\'année universitaire...');
    final prefs = await AppStorage.sharedPrefs;
    await prefs.setInt('annee_id', anneeId);
    print('✅ Année universitaire sauvegardée: $anneeId');

    // Créer l'objet utilisateur à partir des données
    print('👤 Création de l\'objet User...');
    user = User.fromJson(userData);
    print('✅ User créé: ${user?.name}');

    await prefs.setString('user', jsonEncode(user!.toJson()));
    print('✅ User sauvegardé en local');

    print('🎉 Connexion réussie! Navigation vers BottomNavScreen...');
    Alert.success(AppText.loginSuccessful, 'Bienvenue ${user?.name}');
    Get.offAll(() => const BottomNavScreen());
  } catch (e, stackTrace) {
    print('❌ Erreur lors du login: $e');
    print('📍 StackTrace: $stackTrace');
    Alert.error(AppText.loginFailed, (e is ApiError) ? e.message : AppText.somethingWentWrong);
  } finally {
    print('🏁 Fin du processus de login');
    isLoading = false;
  }
}
  /// Handles the API login flow for email/password or phone/OTP
  // Future<void> loginUser(String endpoint, {required Map<String, dynamic> body}) async {
  //   isLoading = true;
  //
  //   try {
  //     print("sssssssssssssssssssssssssss");
  //     final res = await ApiService().publicRequest(endpoint, method: 'POST', body: body);
  //
  //     if (!res.success) throw Exception(res.message ?? AppText.loginFailed);
  //
  //     final data = res.data;
  //     if (data['access_token'] == null || data['user'] == null) {
  //       throw ApiError('Invalid login response');
  //     }
  //
  //     await AppStorage.saveAccessToken(data['access_token']);
  //
  //     user = User.fromJson(data['user']);
  //
  //     final prefs = await AppStorage.sharedPrefs;
  //     await prefs.setString('user', jsonEncode(user!.toJson()));
  //
  //     Alert.success(AppText.loginSuccessful, 'Welcome ${user?.name}');
  //
  //     Get.offAll(() => const BottomNavScreen()); // Navigate to BottomNavScreen after successful login
  //   } catch (e) {
  //     Alert.error(AppText.loginFailed, (e is ApiError) ? e.message : AppText.somethingWentWrong);
  //   } finally {
  //     isLoading = false;
  //   }
  // }

  /// Logs the user out
  Future<bool> logout({bool alert = true}) async {
    isLoading = true;

    try {
      await AppStorage.clearSecureData();

      final prefs = await AppStorage.sharedPrefs;
      await prefs.remove('user');

      token = null;
      clearUser(); // ✅ or _user.value = null;

      if (alert) Alert.success('Déconnexion avec succées', 'Vous avez été déconnecté.');

      return true; // ✅ success
    } catch (e) {
      if (alert) Alert.error('Déconnexion échoué', "Veuillez réessayer.");
      return false;
    } finally {
      isLoading = false;
    }
  }

  Future<void> loadUser({bool silently = false}) async {
    isLoading = true;

    try {
      if (!silently) print('👤 ========== DÉBUT LOADUSER ==========');
      if (!silently) print('👤 Chargement des données utilisateur...');

      final token = await AppStorage.getAccessToken();

      if (token == null) {
        if (!silently) print('❌ Token non trouvé');
        throw Exception("Token not found");
      }

      print('🔑 Token présent: ${token.substring(0, 30)}...');

      // Récupérer l'id_etudiant depuis les données locales
      final prefs = await AppStorage.sharedPrefs;
      final userJson = prefs.getString('user');

      if (userJson == null) {
        if (!silently) print('❌ Données utilisateur locales non trouvées');
        throw Exception("User data not found");
      }

      final localUserData = jsonDecode(userJson);
      final etudiantId = localUserData['id_etudiant'] ?? localUserData['id'];
      final anneeId = localUserData['annee_id'] ?? EndPoints.anneeId;

      if (!silently) {
        print('📍 Données récupérées depuis local storage:');
        print('   - ID Étudiant: $etudiantId (type: ${etudiantId.runtimeType})');
        print('   - Année ID: $anneeId (type: ${anneeId.runtimeType})');
      }

      final body = {
        'annee_id': anneeId,
        'id': etudiantId,
      };

      if (!silently) {
        print('📤 Appel API etudiant/get_by_id...');
        print('🔗 URL complète: ${EndPoints.etudiantById}');
        print('📦 Body: $body');
      }

      final res = await ApiService().request(
        EndPoints.etudiantById,
        method: 'POST',
        body: body,
      );

      if (!silently) {
        print('📥 Réponse reçue:');
        print('   - Success: ${res.success}');
        print('   - Message: ${res.message}');
        print('   - Data keys: ${res.data.keys.toList()}');
      }

      if (!res.success) {
        if (!silently) {
          print('❌ Échec de récupération: ${res.message}');
          print('   - Data complet: ${res.data}');
        }
        throw Exception(res.message ?? 'Échec récupération profil');
      }

      if (!silently) print('✅ Données reçues avec succès');

      // Créer l'objet User à partir de la réponse
      // Le fromJson gère maintenant le format avec 'etudiant'
      user = User.fromJson(res.data);

      // Conserver le token existant (pas retourné par cette API)
      if (user != null) {
        user!.apiToken = token;
      }

      // Sauvegarder les données mises à jour
      await prefs.setString('user', jsonEncode(user!.toJson()));

      if (!silently) {
        print('✅ Utilisateur chargé avec succès:');
        print('   - Nom: ${user?.name}');
        print('   - CIN: ${user?.cin}');
        print('   - Numéro: ${user?.numeroInscription}');
        print('   - Niveau: ${user?.niveauLabel}');
        print('   - Spécialité: ${user?.specialiteLabel}');
        print('👤 ========== FIN LOADUSER OK ==========');
      }

    } catch (e, stackTrace) {
      if (!silently) {
        print('❌ ========== ERREUR LOADUSER ==========');
        print('❌ Type d\'erreur: ${e.runtimeType}');
        print('❌ Message: $e');
        print('📍 StackTrace: $stackTrace');
        print('❌ ========== FIN ERREUR LOADUSER ==========');
      }

      // Ne pas logout automatiquement si c'est juste une erreur de chargement
      // await logout(alert: false);
    } finally {
      isLoading = false;
    }
  }

  Future<bool> checkLoginStatus() async {
    final token = await AppStorage.getAccessToken();
    return token != null;
  }

  /// Récupère l'année universitaire stockée
  Future<int?> getStoredAnneeId() async {
    try {
      final prefs = await AppStorage.sharedPrefs;
      return prefs.getInt('annee_id');
    } catch (e) {
      print('❌ Erreur lors de la récupération de l\'année universitaire: $e');
      return null;
    }
  }

  /// Sauvegarde l'année universitaire
  Future<void> saveAnneeId(int anneeId) async {
    try {
      final prefs = await AppStorage.sharedPrefs;
      await prefs.setInt('annee_id', anneeId);
      print('✅ Année universitaire sauvegardée: $anneeId');
    } catch (e) {
      print('❌ Erreur lors de la sauvegarde de l\'année universitaire: $e');
    }
  }

  // Future<String?> sendOtp(String identifier) async {
  //   final res = await ApiService().publicRequest(EndPoints.login, method: 'POST', body: {'identifier': identifier});

  //   if (!res.success) throw Exception(res.message ?? 'Failed to send OTP');

  // }
}
