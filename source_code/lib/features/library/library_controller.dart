import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:my_school/features/library/models/book_category_model.dart';
import 'package:my_school/features/library/models/book_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class LibraryController extends GetxController {
  // States
  final int _limit = 10;
  final RxInt _page = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isFetching = false.obs;
  final RxList<BookModel> _books = <BookModel>[].obs;
  final RxList<BookCategoryModel> _categories = <BookCategoryModel>[].obs;
  final Rx<BookCategoryModel?> _selectedCategory = Rx<BookCategoryModel?>(null);

  // Scroll
  final ScrollController scrollController = ScrollController();

  // Getters
  bool get hasMore => _hasMore.value;
  bool get isFetching => _isFetching.value;
  List<BookModel> get books => _books;
  List<BookCategoryModel> get categories => _categories;
  BookCategoryModel? get selectedCategory => _selectedCategory.value;

  // Setters
  set selectedCategory(BookCategoryModel? value) {
    _selectedCategory.value = value;
    fetchBooks(refresh: true);
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 100 && !isFetching && hasMore) {
      fetchBooks();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchBooks(); // initial load
    scrollController.addListener(_scrollListener);
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> fetchCategories() async {
    try {
      final response = await ApiService().request(EndPoints.bookCategories);
      final List<dynamic> data = response.data;
      _categories.value = data.map((e) => BookCategoryModel.fromJson(e)).toList();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> fetchBooks({bool refresh = false}) async {
    if (refresh) {
      _page.value = 1;
      _hasMore.value = true;
      _books.clear();
    }

    if (!_hasMore.value || _isFetching.value) return;

    _isFetching.value = true;

    try {
      final Map<String, dynamic> params = {'page': _page.value, 'limit': _limit};
      if (selectedCategory != null) params['category_id'] = selectedCategory!.id;

      final uri = Uri.parse(EndPoints.libraryBooks).replace(queryParameters: params.map((k, v) => MapEntry(k, v.toString())));

      final response = await ApiService().request(uri.toString());
      
      if (!response.success) throw ApiError(response.message ?? AppText.somethingWentWrong);

      final List<dynamic> data = response.data['books'];
      final items = data.map((e) => BookModel.fromJson(e)).toList();

      if (items.length < _limit) _hasMore.value = false;

      final existingIds = _books.map((b) => b.id).toSet();
      items.removeWhere((item) => existingIds.contains(item.id));

      _books.addAll(items);

      _page.value++;
    } catch (e) {
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }

  Future<void> refreshBooks() async {
    await fetchBooks(refresh: true);
  }

  void onCategoryChanged(BookCategoryModel? category) {
    selectedCategory = category;
  }
}
