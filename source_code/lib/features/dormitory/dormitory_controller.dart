import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/dormitory/dormitory_room_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class DormitoryController extends GetxController {
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final ScrollController scrollController = ScrollController();
  final RxList<DormitoryRoom> _dormitories = <DormitoryRoom>[].obs;

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<DormitoryRoom> get dormitories => _dormitories;

  @override
  void onInit() {
    super.onInit();
    fetchDormitories(); // Initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchDormitories();
    }
  }

  Future<void> fetchDormitories({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      dormitories.clear();
    }

    if (!hasMore || isFetching) return;

    try {
      _isFetching.value = true;

      final params = {'page': _page.value, 'limit': _limit};

      final uri = Uri.parse(EndPoints.dormitoryRooms).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());

      final List<dynamic> data = response.data['rooms'] ?? [];

      final List<DormitoryRoom> items = data.map((e) => DormitoryRoom.fromJson(e)).toList();

      _hasMore.value = response.data['links']?['next'] != null;

      // Avoid duplicates
      final existingIds = dormitories.map((n) => n.id).toSet();
      items.removeWhere((n) => existingIds.contains(n.id));

      _dormitories.addAllIf(items.isNotEmpty, items); // Append

      _page.value++;

      // Recursive fetch if limit not met and more data available
      if (hasMore && items.length < _limit) fetchDormitories();
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }
}
