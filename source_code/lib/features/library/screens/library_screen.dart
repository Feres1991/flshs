import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/library/library_controller.dart';
import 'package:my_school/features/library/models/book_model.dart';
import 'package:my_school/features/library/models/book_category_model.dart';
import 'package:my_school/features/library/screens/book_details_modal.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LibraryController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Obx(() {
        if (controller.isFetching && controller.books.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, controller),
            const SizedBox(height: 5),
            Expanded(
              child: controller.books.isEmpty && !controller.hasMore
                  ? NoData()
                  : RefreshIndicator(
                      onRefresh: controller.refreshBooks,
                      child: _buildBookList(controller.books, controller),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(BuildContext context, LibraryController controller) {
    return AppBar(
      automaticallyImplyLeading: true,
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Text(AppText.library, style: AppStyles.bodyText),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: DropdownButtonHideUnderline(
            child: Obx(
              () => SizedBox(
                width: 150,
                child: DropdownButton<BookCategoryModel?>(
                  isExpanded: true,
                  value: controller.selectedCategory,
                  dropdownColor: Colors.white,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                  style: AppStyles.smallText.copyWith(color: AppColors.primary),
                  onChanged: controller.onCategoryChanged,
                  items: [
                    DropdownMenuItem(value: null, child: Text(AppText.all)),
                    ...controller.categories.map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookCard(BookModel book, LibraryController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppStyles.box(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.network(
              book.coverImage,
              width: 80,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, size: 80),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, overflow: TextOverflow.ellipsis, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${AppText.author}: ${book.author}', style: AppStyles.smallText),
                const SizedBox(height: 4),
                Text('${AppText.isbn}: ${book.isbn}', style: AppStyles.smallText.copyWith(color: AppColors.danger)),
                const SizedBox(height: 8),
                if (book.stock > 0)
                  AppLabel(
                    '${AppText.available} (${book.stock})',
                    color: AppColors.success,
                    light: true,
                  )
                else
                  AppLabel(AppText.notAvailable, color: AppColors.danger, light: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookList(List<BookModel> books, LibraryController controller) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: controller.scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () => showBookDetailsModal(context, book),
                child: _buildBookCard(book, controller),
              );
            },
          ),
        ),
        if (controller.isFetching) const Center(child: CircularProgressIndicator(padding: EdgeInsets.all(8)))
      ],
    );
  }

  void showBookDetailsModal(BuildContext context, BookModel book) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: BookDetailsModalContent(book: book),
      ),
    );
  }
}
