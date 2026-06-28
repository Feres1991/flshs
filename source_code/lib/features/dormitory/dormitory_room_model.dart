class DormitoryRoom {
  final int id;
  final String roomNumber;
  final int numberOfBed;
  final int availableBed;
  final int costPerBed;
  final String dormitoryName;
  final String roomType;

  DormitoryRoom({
    required this.id,
    required this.roomNumber,
    required this.numberOfBed,
    required this.availableBed,
    required this.costPerBed,
    required this.dormitoryName,
    required this.roomType,
  });

  factory DormitoryRoom.fromJson(Map<String, dynamic> json) {
    return DormitoryRoom(
      id: json['id'],
      roomNumber: json['room_number'],
      numberOfBed: json['number_of_bed'],
      availableBed: json['available_bed'],
      costPerBed: json['cost_per_bed'],
      dormitoryName: json['dormitory']['name'],
      roomType: json['room_type']['name'],
    );
  }

  bool get isAvailable => availableBed > 0;
}
