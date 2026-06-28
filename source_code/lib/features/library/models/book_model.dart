import 'package:my_school/features/library/models/book_category_model.dart';

class BookModel {
  final int id;
  final String title;
  final String? isbn;
  final String author;
  final String? edition;
  final String? publisher;
  final DateTime? purchaseDate;
  final double? price;
  final int stock;
  final BookCategoryModel category;
  final String coverImage;

  BookModel({
    required this.id,
    required this.title,
    this.isbn,
    required this.author,
    this.edition,
    this.publisher,
    this.purchaseDate,
    this.price,
    required this.stock,
    required this.category,
    required this.coverImage,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'],
      title: json['title'],
      isbn: json['isbn_clean'], // using isbn_clean
      author: json['author'],
      edition: json['edition'],
      publisher: json['publisher'],
      purchaseDate: json['purchase_date'] != null ? DateTime.parse(json['purchase_date']) : null,
      price: (json['price'] as num?)?.toDouble(),
      stock: json['stock'],
      category: BookCategoryModel.fromJson(json['category']),
      coverImage: json['cover_image'],
    );
  }
}
