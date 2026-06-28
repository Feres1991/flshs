import 'package:my_school/features/online_exam/models/online_exam_status.dart';
import 'package:my_school/features/online_exam/models/question_model.dart';
import 'package:my_school/utils/strings.dart';

class OnlineExam {
  final int id;
  final String title;
  final String instruction;
  final String subject;
  final DateTime startAt;
  final DateTime endAt;
  final int totalMarks;
  final int passingMark;
  final OnlineExamStatus status;
  List<Question> questions;

  OnlineExam({
    required this.id,
    required this.title,
    required this.instruction,
    required this.subject,
    required this.startAt,
    required this.endAt,
    required this.totalMarks,
    required this.passingMark,
    required this.status,
    this.questions = const [],
  });

  bool get isRunning {
    final now = DateTime.now();
    Duration grace = const Duration(seconds: 30); // give a breathing space
    return status == OnlineExamStatus.active && now.isAfter(startAt.subtract(grace)) && now.isBefore(endAt.add(grace));
  }

  Duration get duration => endAt.difference(startAt);
  Duration get remainingDuration => endAt.difference(DateTime.now());

  num get totalQuestion => questions.length;
  num get totalAnswered => questions.where((q) => q.studentAnswer != null).length;
  num get totalSkipped => questions.where((q) => q.studentAnswer == null).length;

  num get correctAnswered => questions.where((q) => q.isCorrect == true).length;
  num get wrongAnswered => questions.where((q) => q.isCorrect == false).length;

  double get marksObtained => questions.fold<double>(0, (sum, q) => sum + q.marksObtained);
  double get marksPercentage => marksObtained / totalMarks * 100;
  bool get isPassed => marksPercentage >= passingMark;

  factory OnlineExam.fromJson(Map<String, dynamic> json) {
    final start = json['start_at'] != null ? DateTime.parse(json['start_at']).toLocal() : DateTime.now();
    final end = json['end_at'] != null ? DateTime.parse(json['end_at']).toLocal() : DateTime.now();
    return OnlineExam(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      instruction: json['instruction'] ?? '',
      subject: json['subject'] ?? AppText.unknown,
      startAt: start,
      endAt: end,
      totalMarks: json['marks_sum'] ?? 0,
      passingMark: json['passing_mark'] ?? 0,
      status: OnlineExamStatus.from(json['status'] ?? 'unknown'),
      questions: (json['questions'] as List? ?? []).whereType<Map<String, dynamic>>().map((q) => Question.fromJson(q)).toList(),
    );
  }
}
