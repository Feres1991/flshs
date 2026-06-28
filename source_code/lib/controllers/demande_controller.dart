import 'package:get/get.dart';
import 'package:my_school/models/demande.dart';
import 'package:my_school/services/demande_service.dart';
import 'package:my_school/utils/alert.dart';

class DemandeController extends GetxController {
  final DemandeService _service = DemandeService();

  // Observable list des demandes
  final RxList<Demande> demandes = <Demande>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isFetching = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDemandes();
  }

  /// Récupérer la liste des demandes
  Future<void> fetchDemandes() async {
    try {
      isFetching.value = true;
      final result = await _service.getDemandesList();
      demandes.value = result;
    } catch (e) {
      print('❌ Erreur lors de la récupération des demandes: $e');
      Alert.error('Erreur', 'Impossible de charger les demandes');
    } finally {
      isFetching.value = false;
    }
  }

  /// Rafraîchir la liste
  Future<void> refreshDemandes() async {
    await fetchDemandes();
  }

  /// Créer une nouvelle demande
  Future<void> createDemande({
    required String raison,
    required String langue,
  }) async {
    try {
      isLoading.value = true;
      final response = await _service.createDemande(
        raison: raison,
        langue: langue,
      );

      if (response.success) {
        Alert.success('Succès', 'Demande créée avec succès');
        await fetchDemandes(); // Rafraîchir la liste
      } else {
        Alert.error('Erreur', response.message ?? 'Échec de la création');
      }
    } catch (e) {
      Alert.error('Erreur', 'Une erreur est survenue');
    } finally {
      isLoading.value = false;
    }
  }

  /// Annuler une demande
  Future<void> cancelDemande(int demandeId) async {
    try {
      isLoading.value = true;
      final response = await _service.cancelDemande(demandeId);

      if (response.success) {
        Alert.success('Succès', 'Demande annulée');
        await fetchDemandes(); // Rafraîchir la liste
      } else {
        Alert.error('Erreur', response.message ?? 'Échec de l\'annulation');
      }
    } catch (e) {
      Alert.error('Erreur', 'Une erreur est survenue');
    } finally {
      isLoading.value = false;
    }
  }
}

