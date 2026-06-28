import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/services/app_storage.dart';
import 'package:my_school/utils/end_points.dart';

/// Widget de test rapide pour valider l'intégration backend
///
/// UTILISATION RAPIDE :
/// 1. Importez ce fichier dans votre main.dart
/// 2. Remplacez temporairement votre home par QuickTestScreen()
/// 3. Lancez l'app et cliquez sur "Tester l'intégration"
/// 4. Vérifiez les résultats
///
/// ```dart
/// // Dans main.dart
/// import 'package:my_school/quick_test_integration.dart';
///
/// MaterialApp(
///   home: QuickTestScreen(), // Temporaire pour tester
/// )
/// ```

class QuickTestScreen extends StatefulWidget {
  const QuickTestScreen({super.key});

  @override
  State<QuickTestScreen> createState() => _QuickTestScreenState();
}

class _QuickTestScreenState extends State<QuickTestScreen> {
  final List<TestResult> _results = [];
  bool _isRunning = false;

  void _addResult(String test, bool success, String message) {
    setState(() {
      _results.add(TestResult(
        testName: test,
        success: success,
        message: message,
        timestamp: DateTime.now(),
      ));
    });
  }

  Future<void> _runAllTests() async {
    setState(() {
      _results.clear();
      _isRunning = true;
    });

    await _test1ConfigurationCheck();
    await Future.delayed(const Duration(milliseconds: 500));

    await _test2LoginFlow();
    await Future.delayed(const Duration(milliseconds: 500));

    await _test3TokenStorage();
    await Future.delayed(const Duration(milliseconds: 500));

    await _test4UserData();

    setState(() {
      _isRunning = false;
    });

    _showSummary();
  }

  Future<void> _test1ConfigurationCheck() async {
    try {
      final baseUrl = EndPoints.baseUrl;
      final anneeId = EndPoints.anneeId;
      final apiPassword = EndPoints.apiPassword;
      final compte = EndPoints.compte;
      final role = EndPoints.role;

      final isCorrect = baseUrl == 'https://flshs.scolarite.backcresus-institut.ovh/api' &&
          anneeId == 4 &&
          apiPassword == '3KbmGc5tZhuDbPtb' &&
          compte == 3 &&
          role == 3;

      if (isCorrect) {
        _addResult(
          '1. Configuration',
          true,
          'URL et paramètres corrects ✓',
        );
      } else {
        _addResult(
          '1. Configuration',
          false,
          'Paramètres incorrects dans end_points.dart',
        );
      }
    } catch (e) {
      _addResult('1. Configuration', false, 'Erreur: $e');
    }
  }

  Future<void> _test2LoginFlow() async {
    try {
      final authController = Get.put(AuthController());

      await authController.login('14072272', '14072272',1);

      if (authController.user != null) {
        _addResult(
          '2. Flux de connexion',
          true,
          'Connexion réussie pour ${authController.user!.name} ✓',
        );
      } else {
        _addResult(
          '2. Flux de connexion',
          false,
          'Connexion échouée - user est null',
        );
      }
    } catch (e) {
      _addResult('2. Flux de connexion', false, 'Erreur: $e');
    }
  }

  Future<void> _test3TokenStorage() async {
    try {
      final token = await AppStorage.getAccessToken();

      if (token != null && token.isNotEmpty) {
        final parts = token.split('.');
        if (parts.length == 3) {
          _addResult(
            '3. Stockage du token',
            true,
            'Token JWT valide sauvegardé (${token.length} caractères) ✓',
          );
        } else {
          _addResult(
            '3. Stockage du token',
            false,
            'Token invalide (format JWT incorrect)',
          );
        }
      } else {
        _addResult(
          '3. Stockage du token',
          false,
          'Aucun token trouvé en storage',
        );
      }
    } catch (e) {
      _addResult('3. Stockage du token', false, 'Erreur: $e');
    }
  }

  Future<void> _test4UserData() async {
    try {
      final authController = Get.find<AuthController>();

      if (authController.user != null) {
        final user = authController.user!;
        final hasRequiredFields = user.id != null &&
            user.name != null &&
            user.cin != null &&
            user.idEtudiant != null &&
            user.apiToken != null;

        if (hasRequiredFields) {
          _addResult(
            '4. Données utilisateur',
            true,
            'Tous les champs requis présents ✓\n'
            '  • ID: ${user.id}\n'
            '  • Nom: ${user.name}\n'
            '  • CIN: ${user.cin}\n'
            '  • ID Étudiant: ${user.idEtudiant}',
          );
        } else {
          _addResult(
            '4. Données utilisateur',
            false,
            'Champs manquants dans le modèle User',
          );
        }
      } else {
        _addResult(
          '4. Données utilisateur',
          false,
          'Aucun utilisateur connecté',
        );
      }
    } catch (e) {
      _addResult('4. Données utilisateur', false, 'Erreur: $e');
    }
  }

  void _showSummary() {
    final successful = _results.where((r) => r.success).length;
    final total = _results.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📊 Résultat des tests'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$successful/$total tests réussis',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (successful == total)
              const Text(
                '🎉 Intégration réussie !\n\nVotre backend est correctement intégré.',
                style: TextStyle(color: Colors.green),
              )
            else
              const Text(
                '⚠️ Quelques tests ont échoué.\n\nVérifiez les résultats ci-dessus.',
                style: TextStyle(color: Colors.orange),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final successful = _results.where((r) => r.success).length;
    final failed = _results.where((r) => !r.success).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🧪 Test Intégration Backend'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // En-tête avec statistiques
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                const Text(
                  'Test d\'intégration rapide',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Vérifie que votre API backend est correctement intégrée',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                if (_results.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatBadge('✅ Réussis', successful, Colors.green),
                      _buildStatBadge('❌ Échoués', failed, Colors.red),
                      _buildStatBadge('📊 Total', _results.length, Colors.blue),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Liste des résultats
          Expanded(
            child: _results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.science,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Prêt pour les tests',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cliquez sur le bouton ci-dessous',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                result.success ? Colors.green : Colors.red,
                            child: Icon(
                              result.success ? Icons.check : Icons.close,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            result.testName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(result.message),
                          ),
                          trailing: Text(
                            _formatTime(result.timestamp),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bouton de test
          Container(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isRunning ? null : _runAllTests,
                icon: _isRunning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.play_arrow),
                label: Text(
                  _isRunning ? 'Tests en cours...' : 'Lancer les tests',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, int value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color),
          ),
          child: Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }
}

class TestResult {
  final String testName;
  final bool success;
  final String message;
  final DateTime timestamp;

  TestResult({
    required this.testName,
    required this.success,
    required this.message,
    required this.timestamp,
  });
}

