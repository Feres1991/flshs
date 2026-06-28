class BookCategoryModel {
  final int id;
  final String name;
  final String slug;
  final int position;
  final bool status;

  BookCategoryModel({required this.id, required this.name, required this.slug, required this.position, required this.status});

  factory BookCategoryModel.fromJson(Map<String, dynamic> json) {
    return BookCategoryModel(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      position: json['position'],
      status: json['status'],
    );
  }
}
