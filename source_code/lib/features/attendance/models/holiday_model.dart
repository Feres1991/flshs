class HolidayModel {
  final int id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;

  HolidayModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    return HolidayModel(
      id: json['id'],
      name: json['name'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
    );
  }

  // Check if a date is within the holiday range
  bool isDateInHoliday(DateTime date) {
    return date.isAfter(startDate.subtract(const Duration(days: 1))) && date.isBefore(endDate.add(const Duration(days: 1)));
  }
}
