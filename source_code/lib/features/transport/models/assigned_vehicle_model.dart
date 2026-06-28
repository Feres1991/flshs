class AssignedVehicleModel {
  final int id;
  final String model;
  final String yearMade;
  final String conveyanceNumber;
  final String registrationNumber;
  final String chassisNumber;
  final String capacity;
  final String driverName;
  final String driverLicense;
  final String driverContact;
  final String imageUrl;
  final String note;

  AssignedVehicleModel({
    required this.id,
    required this.model,
    required this.yearMade,
    required this.conveyanceNumber,
    required this.registrationNumber,
    required this.chassisNumber,
    required this.capacity,
    required this.driverName,
    required this.driverLicense,
    required this.driverContact,
    required this.imageUrl,
    required this.note,
  });

  factory AssignedVehicleModel.fromJson(Map<String, dynamic> json) {
    return AssignedVehicleModel(
      id: json['id'],
      model: json['model'] ?? '',
      yearMade: json['year_made'] ?? '',
      conveyanceNumber: json['conveyance_number'] ?? '',
      registrationNumber: json['registration_number'] ?? '',
      chassisNumber: json['chassis_number'] ?? '',
      capacity: json['capacity'] ?? '',
      driverName: json['driver_name'] ?? '',
      driverLicense: json['driver_license'] ?? '',
      driverContact: json['driver_contact'] ?? '',
      imageUrl: json['image_url'] ?? '',
      note: json['note'] ?? '',
    );
  }
}
