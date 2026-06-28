class TransportPathModel {
  final int id;
  final String name;
  final String address;

  TransportPathModel({
    required this.id,
    required this.name,
    required this.address,
  });

  factory TransportPathModel.fromJson(Map<String, dynamic> json) {
    return TransportPathModel(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
    );
  }
}
