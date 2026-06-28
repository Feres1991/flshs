class ExaminationModel {
  final int id;
  final String name;
  final List<Schedule> schedules;

  ExaminationModel({required this.id, required this.name, required this.schedules});

  factory ExaminationModel.fromJson(Map<String, dynamic> json) {
    return ExaminationModel(
      id: json['id'],
      name: json['exam']['name'],
      schedules: (json['schedules'] as List).map((e) => Schedule.fromJson(e)).toList(),
    );
  }
}

class Schedule {
  final int id;
  final String subject;
  final DateTime date;
  final String start;
  final String end;
  final String room;

  Schedule({required this.id, required this.subject, required this.date, required this.start, required this.end, required this.room});

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'],
      subject: json['subject'],
      date: DateTime.parse(json['date']),
      start: json['start'],
      end: json['end'],
      room: json['room'],
    );
  }
}
