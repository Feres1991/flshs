class SliderModel {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final int position;
  final bool status;

  SliderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.position,
    required this.status,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      imageUrl: json['image_url'],
      position: json['position'],
      status: json['status'],
    );
  }
}
