import 'package:my_school/models/teacher.dart';

class Subject {
  final String name;
  final String code;
  final String type;
  final Teacher? teacher;

  Subject({required this.name, required this.code, this.type = '', this.teacher});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'],
      code: json['code'],
      type: json['type'],
      teacher: json['teacher'] != null ? Teacher.fromJson(json['teacher']) : null,
    );
  }
}
