import 'package:my_school/features/attendance/attendance_status_enum.dart';

class AttendanceModel {
  final int id;
  final DateTime date;
  final AttendanceStatus status;
  final String note;

  AttendanceModel({required this.id, required this.date, required this.status, required this.note});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      date: DateTime.parse(json['date']),
      status: AttendanceStatus.from(json['status']),
      note: json['note'] as String,
    );
  }
}
