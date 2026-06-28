
class NoticeModel {
  final int id;
  final String title;
  final String description;
  final String? image;
  final int position;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String timeAge;

  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    required this.position,
    required this.createdAt,
    required this.updatedAt,
    required this.timeAge,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      image: json['image'],
      position: json['position'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      timeAge: json['time_age'],
    );
  }
}
