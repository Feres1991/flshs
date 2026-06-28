import 'package:get/get.dart';
import 'package:my_school/features/onboarding/models/slider_model.dart';

class OnboardingController extends GetxController {
  final RxBool _isLoading = true.obs;
  final RxList<SliderModel> _sliders = <SliderModel>[].obs;

  bool get isLoading => _isLoading.value;
  List<SliderModel> get sliders => _sliders;

  @override
  void onInit() {
    super.onInit();
    // API désactivée : app/slider n'existe pas dans le backend
    // fetchSliders();
    _initWithoutSliders();
  }

  /// Initialisation sans appel API - redirige vers le login
  void _initWithoutSliders() {
    _isLoading.value = true;
    // Simulation d'un court délai pour l'affichage du logo
    Future.delayed(const Duration(milliseconds: 500), () {
      _sliders.clear();
      _isLoading.value = false;
    });
  }

  Future<void> fetchSliders() async {
    // API désactivée : cette route n'existe pas dans le backend
    // Si vous ajoutez cette API plus tard, décommentez ce code
    /*
    try {
      _isLoading.value = true;
      final response = await ApiService().publicRequest(EndPoints.appSlider);
      final List data = response.data;
      _sliders.value = data.map((e) => SliderModel.fromJson(e)).toList();
    } catch (e) {
      _sliders.clear();
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isLoading.value = false;
    }
    */
  }
}
