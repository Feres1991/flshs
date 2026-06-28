import 'package:flutter/material.dart';
import 'package:my_school/features/library/models/book_model.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';

class BookDetailsModalContent extends StatelessWidget {
  final BookModel book;

  const BookDetailsModalContent({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  book.coverImage,
                  width: 120,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, size: 120),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(book.title, style: AppStyles.titleText, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            _buildDetailRow(AppText.author, book.author),
            _buildDetailRow(AppText.category, book.category.name),
            if (book.publisher != null) _buildDetailRow(AppText.publisher, book.publisher!),
            if (book.edition != null) _buildDetailRow(AppText.edition, book.edition!),
            if (book.isbn != null) _buildDetailRow(AppText.isbn, book.isbn!),
            _buildDetailRow(AppText.availability, book.stock > 0 ? '${AppText.available} (${book.stock})' : AppText.notAvailable),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: AppStyles.bodyText,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
