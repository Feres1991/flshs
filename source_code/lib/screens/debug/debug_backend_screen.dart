import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/end_points.dart';

/// Widget de débogage pour tester l'intégration de l'API backend
///
/// UTILISATION :
/// Ajoutez ce widget dans votre app pour accéder aux outils de débogage
///
/// Exemple dans main.dart :
/// ```dart
/// floatingActionButton: FloatingActionButton(
///   onPressed: () => Get.to(() => DebugBackendScreen()),
///   child: Icon(Icons.bug_report),
/// ),
/// ```
class DebugBackendScreen extends StatefulWidget {
  const DebugBackendScreen({super.key});

  @override
  State<DebugBackendScreen> createState() => _DebugBackendScreenState();
}

class _DebugBackendScreenState extends State<DebugBackendScreen> {
  String _output = 'Prêt pour les tests...';
  bool _isLoading = false;

  void _log(String message) {
    setState(() {
      _output += '\n\n$message';
    });
    debugPrint('[DEBUG] $message');
  }

  void _clear() {
    setState(() {
      _output = 'Logs effacés...';
    });
  }

  Future<void> _testLogin() async {
    setState(() {
      _isLoading = true;
      _output = '🔄 Test de connexion en cours...\n';
    });

    try {
      _log('📤 Envoi de la requête à : ${EndPoints.login}');
      _log('📦 Paramètres : annee_id=${EndPoints.anneeId}, compte=${EndPoints.compte}, role=${EndPoints.role}');

      final authController = Get.find<AuthController>();
      await authController.login('14072272', '14072272',1);

      _log('✅ Connexion réussie !');
      _log('👤 Utilisateur : ${authController.user?.name}');
      _log('🎫 Token : ${authController.user?.apiToken?.substring(0, 50)}...');
    } catch (e) {
      _log('❌ Erreur : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkToken() async {
    setState(() => _output = '🔍 Vérification du token...\n');

    try {
      final token = await AppStorage.getAccessToken();

      if (token != null) {
        _log('✅ Token trouvé !');
        _log('🎫 Token (50 premiers caractères) : ${token.substring(0, 50)}...');
        _log('📏 Longueur totale : ${token.length} caractères');

        // Vérifier si le token est un JWT valide
        if (token.split('.').length == 3) {
          _log('✅ Format JWT valide (3 parties)');
        } else {
          _log('⚠️ Format JWT invalide');
        }
      } else {
        _log('❌ Aucun token trouvé');
        _log('💡 Connectez-vous d\'abord');
      }
    } catch (e) {
      _log('❌ Erreur : $e');
    }
  }

  Future<void> _testAuthenticatedRequest() async {
    setState(() {
      _isLoading = true;
      _output = '🔄 Test de requête authentifiée...\n';
    });

    try {
      _log('📤 Envoi d\'une requête authentifiée...');
      _log('🔗 URL : ${EndPoints.profile}');

      final response = await ApiService().request(
        EndPoints.profile,
        method: 'GET',
      );

      if (response.success) {
        _log('✅ Requête réussie !');
        _log('📦 Données reçues : ${response.data.toString().substring(0, 100)}...');
      } else {
        _log('❌ Requête échouée : ${response.message}');
      }
    } catch (e) {
      _log('❌ Erreur : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testPublicRequest() async {
    setState(() {
      _isLoading = true;
      _output = '🔄 Test de requête publique...\n';
    });

    try {
      _log('📤 Envoi d\'une requête publique...');
      _log('🔗 URL : ${EndPoints.appSettings}');

      final response = await ApiService().publicRequest(
        EndPoints.appSettings,
        method: 'GET',
      );

      if (response.success) {
        _log('✅ Requête réussie !');
        _log('📦 Données : ${response.data}');
      } else {
        _log('❌ Requête échouée : ${response.message}');
      }
    } catch (e) {
      _log('❌ Erreur : $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearToken() async {
    setState(() => _output = '🗑️ Suppression du token...\n');

    try {
      await AppStorage.clearSecureData();
      _log('✅ Token supprimé avec succès');
      _log('💡 Vous devez vous reconnecter');
    } catch (e) {
      _log('❌ Erreur : $e');
    }
  }

  Future<void> _checkUserData() async {
    setState(() => _output = '👤 Vérification des données utilisateur...\n');

    try {
      final authController = Get.find<AuthController>();

      if (authController.user != null) {
        final user = authController.user!;
        _log('✅ Utilisateur connecté :');
        _log('  • ID: ${user.id}');
        _log('  • Nom: ${user.name}');
        _log('  • CIN: ${user.cin}');
        _log('  • Email: ${user.email}');
        _log('  • ID Étudiant: ${user.idEtudiant}');
        _log('  • Année: ${user.anneeId}');
        _log('  • Niveau: ${user.niveauId}');
        _log('  • Cycle: ${user.cycleId}');
        _log('  • Actif: ${user.active == 1 ? "Oui" : "Non"}');
      } else {
        _log('❌ Aucun utilisateur connecté');
      }
    } catch (e) {
      _log('❌ Erreur : $e');
    }
  }

  Future<void> _testEndpoints() async {
    setState(() => _output = '🔗 Configuration des endpoints...\n');

    _log('📍 URL de base : ${EndPoints.baseUrl}');
    _log('🔑 Paramètres statiques :');
    _log('  • annee_id : ${EndPoints.anneeId}');
    _log('  • API_PASSWORD : ${EndPoints.apiPassword}');
    _log('  • compte : ${EndPoints.compte}');
    _log('  • role : ${EndPoints.role}');
    _log('');
    _log('🎯 Endpoints disponibles :');
    _log('  • Login : ${EndPoints.login}');
    _log('  • Profile : ${EndPoints.profile}');
    _log('  • Dashboard : ${EndPoints.dashboard}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Debug Backend API'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clear,
            tooltip: 'Effacer les logs',
          ),
        ],
      ),
      body: Column(
        children: [
          // Boutons d'action
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _testLogin,
                  icon: const Icon(Icons.login),
                  label: const Text('Test Login'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _checkToken,
                  icon: const Icon(Icons.vpn_key),
                  label: const Text('Vérifier Token'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _checkUserData,
                  icon: const Icon(Icons.person),
                  label: const Text('Données User'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _testAuthenticatedRequest,
                  icon: const Icon(Icons.lock),
                  label: const Text('Requête Auth'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _testPublicRequest,
                  icon: const Icon(Icons.public),
                  label: const Text('Requête Publique'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _testEndpoints,
                  icon: const Icon(Icons.settings),
                  label: const Text('Config'),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _clearToken,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Supprimer Token'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Zone de logs
          Expanded(
            child: Container(
              color: Colors.black87,
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: SelectableText(
                  _output,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.greenAccent,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),

          // Indicateur de chargement
          if (_isLoading)
            const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

