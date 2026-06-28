import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/notification/notification_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class NotificationController extends GetxController {
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final ScrollController scrollController = ScrollController();
  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<NotificationModel> get notifications => _notifications;

  // Setters
  // set notifications(List<NotificationModel> value) => _notifications.value = value;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications(); // Initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchNotifications();
    }
  }

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      notifications.clear();
    }

    if (!hasMore || isFetching) return;

    try {
      _isFetching.value = true;

      final params = {'page': _page.value, 'limit': _limit};

      final uri = Uri.parse(EndPoints.notifications).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());

      final List<dynamic> data = response.data['notifications'] ?? [];

      final List<NotificationModel> items = data.map((e) => NotificationModel.fromJson(e)).toList();

      if (items.length < _limit) _hasMore.value = false;

      // Avoid duplicates
      final existingIds = notifications.map((n) => n.id).toSet();
      items.removeWhere((n) => existingIds.contains(n.id));

      _notifications.addAllIf(items.isNotEmpty, items); // Append

      _page.value++;

      // Recursive fetch if limit not met and more data available
      if (hasMore && items.length < _limit) fetchNotifications();
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }

  void clearAll({bool onlyRead = true}) async {
    final ids = (onlyRead ? notifications.where((n) => n.read) : notifications).map((n) => n.id).toList();

    if (ids.isEmpty) return;

    final backup = List<NotificationModel>.from(_notifications); // Keep a backup for rollback

    notifications.removeWhere((n) => ids.contains(n.id));

    _notifications.removeWhere((n) => ids.contains(n.id)); // Optimistic UI update
    _hasMore.value = true;
    _page.value = 1;

    try {
      await ApiService().request(EndPoints.notifications, method: 'DELETE', body: {'ids': ids});
      Alert.success(AppText.success, AppText.deletedSuccessfully);
      if (notifications.length < _limit) fetchNotifications();
    } catch (e) {
      _notifications.assignAll(backup);
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }

  Future<void> deleteNotification(String id) async {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;

    final removed = notifications[index];
    notifications.removeAt(index); // optimistic remove

    try {
      await ApiService().request(EndPoints.notificationDelete(id), method: 'DELETE');
      if (notifications.length < _limit) fetchNotifications();
    } catch (e) {
      notifications.insert(index, removed);
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }

  Future<void> markAsRead(NotificationModel item) async {
    if (item.read) return;

    item.readAt = DateTime.now();
    final index = notifications.indexWhere((n) => n.id == item.id);
    notifications.removeAt(index);
    notifications.insert(index, item);

    try {
      await ApiService().request(EndPoints.notificationRead(item.id), method: 'POST');
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }

  Future<void> readAll() async {
    final unreadNotifications = notifications.where((n) => !n.read).toList();

    if (unreadNotifications.isEmpty) {
      Alert.info(AppText.info, AppText.allNotificationsRead);
      return;
    }

    try {
      await ApiService().request(EndPoints.notificationReadAll, method: 'POST');

      // Update UI only after successful response
      for (var notification in unreadNotifications) {
        notification.readAt = DateTime.now();
        final index = notifications.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          notifications[index] = notification;
        }
      }

      _notifications.refresh(); // Trigger UI update

      Alert.success(AppText.success, AppText.markedAllAsRead);
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }
}
