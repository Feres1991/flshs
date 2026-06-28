import 'package:my_school/features/homework/models/homework_status.dart';

class HomeworkModel {
  final int id;
  final String title;
  final String instructions;
  final String? attachmentUrl;
  final DateTime scheduleDate;
  final DateTime submissionDate;
  final Subject subject;
  final Creator creator;
  final double marks;
  SubmissionModel? submission; //  mutable

  HomeworkModel({
    required this.id,
    required this.title,
    required this.instructions,
    required this.attachmentUrl,
    required this.scheduleDate,
    required this.submissionDate,
    required this.subject,
    required this.creator,
    this.marks = 0,
    this.submission,
  });

  factory HomeworkModel.fromJson(Map<String, dynamic> json) {
    return HomeworkModel(
      id: json['id'],
      title: json['title'],
      instructions: json['instructions'],
      attachmentUrl: json['attachment_url'],
      // scheduleDate: DateTime.parse(json['schedule_date']),
      // submissionDate: DateTime.parse(json['submission_date']),

      scheduleDate: DateTime.parse(json['schedule_date']).toLocal(),
      submissionDate: DateTime.parse(json['submission_date']).toLocal(),

      subject: Subject.fromJson(json['subject']),
      creator: Creator.fromJson(json['creator']),
      marks: (json['marks'] as num).toDouble(),
      submission: json['submission'] != null ? SubmissionModel.fromJson(json['submission']) : null,
    );
  }

  /// ✅ Computed isSubmitted status (not from backend)
  bool get isSubmitted => (submission != null);

  /// ✅ Computed student status (not from backend)
  HomeworkStatus get status {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final scheduleDay = DateTime(scheduleDate.year, scheduleDate.month, scheduleDate.day);
    final submissionDay = DateTime(submissionDate.year, submissionDate.month, submissionDate.day);

    return switch (true) {
      _ when isSubmitted => HomeworkStatus.completed,
      _ when today.isAfter(submissionDay) => HomeworkStatus.dateOver,
      _ when today.isBefore(scheduleDay) => HomeworkStatus.upcoming,
      _ => HomeworkStatus.pending,
    };
  }

  /// ✅ Computed student isSubmissionOpen status (not from backend)
  bool get isSubmissionOpen {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final scheduleDay = DateTime(scheduleDate.year, scheduleDate.month, scheduleDate.day);
    final submissionDay = DateTime(submissionDate.year, submissionDate.month, submissionDate.day);

    return !today.isBefore(scheduleDay) && !today.isAfter(submissionDay);
  }
}

class Subject {
  final int id;
  final String name;
  final String code;

  Subject({required this.id, required this.name, required this.code});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(id: json['id'], name: json['name'], code: json['code']);
  }
}

class Creator {
  final int id;
  final String name;

  Creator({required this.id, required this.name});

  factory Creator.fromJson(Map<String, dynamic> json) {
    return Creator(id: json['id'], name: json['name']);
  }
}

class SubmissionModel {
  final int id;
  final String? message;
  final String? attachment;
  final double? mark;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime submittedAt;

  SubmissionModel({required this.id, this.message, this.attachment, this.mark, required this.createdAt, required this.updatedAt, required this.submittedAt});

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['id'],
      message: json['message'],
      attachment: json['attachment'],
      mark: json['mark'] != null ? (json['mark'] as num).toDouble() : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      submittedAt: DateTime.parse(json['submitted_at']),
    );
  }
}
