class PickupLocationModel {
  final int id;
  final String name;
  final String address;

  PickupLocationModel({
    required this.id,
    required this.name,
    required this.address,
  });

  factory PickupLocationModel.fromJson(Map<String, dynamic> json) {
    return PickupLocationModel(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
    );
  }
}
