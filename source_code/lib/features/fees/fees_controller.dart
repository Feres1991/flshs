import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/fees/models/fees_model.dart';
import 'package:my_school/features/fees/models/fees_status.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'package:url_launcher/url_launcher.dart';

class FeesController extends GetxController {
  // States
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final RxList<FeesModel> _fees = <FeesModel>[].obs;
  final Rx<FeesStatus?> _selectedStatus = Rx<FeesStatus?>(null); // null = all

  // Scroll
  final ScrollController scrollController = ScrollController();

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<FeesModel> get fees => _fees;
  FeesStatus? get selectedStatus => _selectedStatus.value;
  List<FeesModel> get filteredFees => (selectedStatus == null) ? fees : fees.where((item) => item.status == selectedStatus).toList();

  // Setters
  set selectedStatus(FeesStatus? value) => _selectedStatus.value = value;

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchFees();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchFees(); // initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> fetchFees({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      fees.clear();
    }

    if (!_hasMore.value) return;

    _isFetching.value = true;

    try {
      final Map<String, dynamic> params = {'page': _page.value, 'limit': _limit};

      final String statusParam = switch (selectedStatus) {
        FeesStatus.paid => 'paid',
        FeesStatus.partial => 'partial',
        FeesStatus.unpaid => 'unpaid',
        FeesStatus.overPaid => 'over_paid',
        _ => '',
      };

      params.addIf(statusParam != '', 'status', statusParam);

      final uri = Uri.parse(EndPoints.fees).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());

      final List<dynamic> data = response.data['fees'];
      final items = data.map((e) => FeesModel.fromJson(e)).toList();

      if (items.length < _limit) _hasMore.value = false;

      final existingIds = _fees.map((f) => f.id).toSet();
      items.removeWhere((item) => existingIds.contains(item.id));

      _fees.addAll(items);

      _page.value++;

      if (hasMore && filteredFees.length < _limit) fetchFees();
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }

  Future<void> refreshFees() async {
    await fetchFees(refresh: true);
  }

  void onStatusChanged(FeesStatus? status) {
    _selectedStatus.value = status;
    fetchFees(refresh: true);
  }

  Future<void> downloadInvoice(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      Alert.error(AppText.error, "Cannot open invoice");
    }
  }
}
