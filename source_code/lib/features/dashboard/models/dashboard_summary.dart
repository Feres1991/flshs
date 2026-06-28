class DashboardSummary {
  final int offlineExam;
  final int onlineExam;
  final int homework;
  final int subject;
  final int teacher;
  final double avgAttendance;

  DashboardSummary({
    required this.offlineExam,
    required this.onlineExam,
    required this.homework,
    required this.subject,
    required this.teacher,
    required this.avgAttendance,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      offlineExam: json['offline_exam'] ?? 0,
      onlineExam: json['online_exam'] ?? 0,
      homework: json['homework'] ?? 0,
      subject: json['subject'] ?? 0,
      teacher: json['teacher'] ?? 0,
      avgAttendance: (json['avg_attendance'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
