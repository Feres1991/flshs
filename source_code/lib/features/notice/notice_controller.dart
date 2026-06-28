import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/notice/notice_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class NoticeController extends GetxController {
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final ScrollController scrollController = ScrollController();
  final RxList<NoticeModel> _notices = <NoticeModel>[].obs;

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<NoticeModel> get notices => _notices;

  @override
  void onInit() {
    super.onInit();
    fetchNotices(); // Initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchNotices();
    }
  }

  Future<void> fetchNotices({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      notices.clear();
    }

    if (!hasMore || isFetching) return;

    try {
      _isFetching.value = true;

      final params = {'page': _page.value, 'limit': _limit};

      final uri = Uri.parse(EndPoints.notices).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());

      final List<dynamic> data = response.data['notices'] ?? [];

      final List<NoticeModel> items = data.map((e) => NoticeModel.fromJson(e)).toList();

      _hasMore.value = response.data['links']?['next'] != null;

      // Avoid duplicates
      final existingIds = notices.map((n) => n.id).toSet();
      items.removeWhere((n) => existingIds.contains(n.id));

      _notices.addAllIf(items.isNotEmpty, items); // Append

      _page.value++;

      // Recursive fetch if limit not met and more data available
      if (hasMore && items.length < _limit) fetchNotices();
    } catch (e) {
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }
}
