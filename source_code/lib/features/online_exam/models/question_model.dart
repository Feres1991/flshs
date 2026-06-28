enum QuestionType {
  singleChoice('single_choice'),
  multipleChoice('multiple_choice'),
  descriptive('descriptive'),
  unknown('unknown');

  final String wire;
  const QuestionType(this.wire);

  static QuestionType from(String value) {
    return QuestionType.values.firstWhere(
      (e) => e.wire.toLowerCase() == value.toLowerCase() || e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => QuestionType.unknown,
    );
  }
}

class Question {
  final int id;
  final String title;
  final QuestionType type;
  final double marks;
  final List<String>? options;

  /// Correct answer from server (can be String, or List of String)
  dynamic correctAnswer;

  /// Student’s selected answer/response
  dynamic studentAnswer;

  /// Marks obtained for this question
  double marksObtained;

  /// Whether answer is correct (optional helper)
  bool get isCorrect => marksObtained > 0;

  Question({
    required this.id,
    required this.title,
    required this.type,
    required this.marks,
    this.options,
    this.correctAnswer,
    this.studentAnswer,
    this.marksObtained = 0,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      title: json['title'],
      type: QuestionType.from(json['type']),
      marks: (json['marks'] as num).toDouble(),
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      correctAnswer: json['correct_answer'],
      studentAnswer: json['student_answer'],
      marksObtained: (json['marks_obtained'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
