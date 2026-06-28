import 'package:my_school/features/library/models/book_model.dart';

class IssuedBookModel {
  final int id;
  final String? note;
  final DateTime issueDate;
  final DateTime dueDate;
  final DateTime? returnedAt;
  final String status;
  final BookModel book;

  IssuedBookModel({
    required this.id,
    this.note,
    required this.issueDate,
    required this.dueDate,
    this.returnedAt,
    required this.status,
    required this.book,
  });

  factory IssuedBookModel.fromJson(Map<String, dynamic> json) {
    return IssuedBookModel(
      id: json['id'],
      note: json['note'],
      issueDate: DateTime.parse(json['issue_date']),
      dueDate: DateTime.parse(json['due_date']),
      returnedAt: json['returned_at'] != null ? DateTime.parse(json['returned_at']) : null,
      status: json['status'],
      book: BookModel.fromJson(json['book']),
    );
  }
}
