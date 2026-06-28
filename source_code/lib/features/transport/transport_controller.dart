import 'package:get/get.dart';
import 'package:my_school/features/transport/models/assigned_vehicle_model.dart';
import 'package:my_school/features/transport/models/conveyance_fee_model.dart';
import 'package:my_school/features/transport/models/pickup_location_model.dart';
import 'package:my_school/features/transport/models/transport_path_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';

class TransportController extends GetxController {
  final ApiService apiService = ApiService();
  final RxBool _isLoading = true.obs;
  final Rx<AssignedVehicleModel?> _vehicle = Rx<AssignedVehicleModel?>(null);
  final RxList<ConveyanceFeeModel> _fees = <ConveyanceFeeModel>[].obs;
  final Rx<TransportPathModel?> _path = Rx<TransportPathModel?>(null);
  final Rx<PickupLocationModel?> _pickupLocation = Rx<PickupLocationModel?>(null);

  bool get isLoading => _isLoading.value;
  AssignedVehicleModel? get vehicle => _vehicle.value;
  List<ConveyanceFeeModel> get fees => _fees;
  TransportPathModel? get path => _path.value;
  PickupLocationModel? get pickupLocation => _pickupLocation.value;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  void fetchData() {
    _isLoading.value = true;
    Future.wait([
      fetchAssignedVehicle(),
      fetchConveyanceFees(),
      fetchAssignedPath(),
      fetchPickupLocation(),
    ]).whenComplete(() {
      _isLoading.value = false;
    });
  }

  Future<void> fetchAssignedVehicle() async {
    try {
      final response = await apiService.request(EndPoints.assignedVehicle);
      if (response.data != null) {
        _vehicle.value = AssignedVehicleModel.fromJson(response.data);
      }
    } catch (e) {
      _vehicle.value = null;
      if (e is! ApiError) rethrow;
    }
  }

  Future<void> fetchConveyanceFees() async {
    try {
      final response = await apiService.request(EndPoints.conveyanceFees);
      final List data = response.data;
      _fees.value = data.map((e) => ConveyanceFeeModel.fromJson(e)).toList();
    } catch (e) {
      _fees.clear();
      if (e is! ApiError) rethrow;
    }
  }

  Future<void> fetchAssignedPath() async {
    try {
      final response = await apiService.request(EndPoints.assignedPath);
      if (response.data != null) {
        _path.value = TransportPathModel.fromJson(response.data);
      }
    } catch (e) {
      _path.value = null;
      if (e is! ApiError) rethrow;
    }
  }

  Future<void> fetchPickupLocation() async {
    try {
      final response = await apiService.request(EndPoints.assignedPickupLocation);
      if (response.data != null) {
        _pickupLocation.value = PickupLocationModel.fromJson(response.data);
      }
    } catch (e) {
      _pickupLocation.value = null;
      if (e is! ApiError) rethrow;
    }
  }

  Future<void> refreshData() async {
    fetchData();
  }
}
