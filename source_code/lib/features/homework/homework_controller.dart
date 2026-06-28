import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/homework/models/homework_model.dart';
import 'package:my_school/features/homework/models/homework_status.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeworkController extends GetxController {
  // States
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final RxList<HomeworkModel> _homeworks = <HomeworkModel>[].obs;
  final Rx<HomeworkStatus?> _selectedStatus = Rx<HomeworkStatus?>(HomeworkStatus.pending); // null = all

  // Scroll
  final ScrollController scrollController = ScrollController();

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<HomeworkModel> get homeworks => _homeworks;
  HomeworkStatus? get selectedStatus => _selectedStatus.value;
  List<HomeworkModel> get filteredHomeworks => (selectedStatus == null) ? homeworks : homeworks.where((item) => item.status == selectedStatus).toList();

  // Setters
  set selectedStatus(HomeworkStatus? value) => _selectedStatus.value = value;
  // set homeworks(List<HomeworkModel> value) => _homeworks.value = value;

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchHomeworks();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchHomeworks(); // initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> fetchHomeworks({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      homeworks.clear();
    }

    if (!_hasMore.value) return;

    _isFetching.value = true;

    try {
      final Map<String, dynamic> params = {'page': _page.value, 'limit': _limit};

      final String statusParam = switch (selectedStatus) {
        HomeworkStatus.pending => 'pending',
        HomeworkStatus.completed => 'completed',
        HomeworkStatus.upcoming => 'upcoming',
        HomeworkStatus.dateOver => 'date_over',
        _ => '',
      };

      params.addIf(statusParam != '', statusParam, true);

      final uri = Uri.parse(EndPoints.homeworks).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());

      if (!response.success) throw ApiError(response.message ?? AppText.somethingWentWrong);

      final List<dynamic> data = response.data;
      final items = data.map((e) => HomeworkModel.fromJson(e)).toList();

      if (items.length < _limit) _hasMore.value = false;

      // Filter out items that already exist in _homeworks
      final existingIds = _homeworks.map((h) => h.id).toSet();
      items.removeWhere((item) => existingIds.contains(item.id));

      _homeworks.addAll(items);

      _page.value++;

      if (hasMore && filteredHomeworks.length < _limit) fetchHomeworks();
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }

  Future<void> refreshHomeworks() async {
    await fetchHomeworks(refresh: true);
  }

  void onStatusChanged(HomeworkStatus? status) {
    _selectedStatus.value = status;
    _hasMore.value = true;
    _page.value = 1;
    if (!isFetching && filteredHomeworks.length < _limit) fetchHomeworks();
  }

  Future<void> downloadAttachment(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      Alert.error(AppText.error, "Cannot open attachment");
    }
  }

  Future<void> submitHomework(HomeworkModel homework, {String? message, File? file}) async {
    try {
      final homeworkId = homework.id;

      final fields = {
        if (message != null) 'message': message,
        if (file != null) 'attachment': file,
      };

      final url = EndPoints.homeworkSubmission(homeworkId.toString());

      final res = await ApiService().request(url, method: 'POST', body: fields); // Make an HTTP POST request to submit the homework using ApiService.

      if (!res.success) throw ApiError(res.message ?? AppText.somethingWentWrong);

      Alert.success(AppText.success, res.message ?? AppText.submittedSuccessfully);

      homework.submission = SubmissionModel.fromJson(res.data);

      final index = homeworks.indexWhere((h) => h.id == homeworkId);
      if (index != -1) homeworks[index] = homework;
    } catch (e) {
      Alert.error(AppText.failed, (e is ApiError) ? e.message : AppText.somethingWentWrong);
      rethrow; // important: let the widget know it failed
    }
  }

  Future<void> deleteHomeworkSubmission(HomeworkModel homework) async {
    try {
      final homeworkId = homework.id;

      final url = EndPoints.homeworkSubmission(homeworkId.toString());

      final res = await ApiService().request(url, method: 'DELETE'); // Make a DELETE request using ApiService

      if (!res.success) throw ApiError(res.message ?? AppText.somethingWentWrong); // Handle unsuccessful response

      Alert.success(AppText.success, res.message ?? AppText.deletedSuccessfully); // Show a success alert and update the local model

      homework.submission = null;

      final index = homeworks.indexWhere((h) => h.id == homeworkId);
      if (index != -1) homeworks[index] = homework;
    } catch (e) {
      Alert.error(AppText.failed, (e is ApiError) ? e.message : AppText.somethingWentWrong); // Show error alert and rethrow for upstream handling
      rethrow; // important: let the widget know it failed
    }
  }
}
