import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:my_school/features/online_exam/models/online_exam_model.dart';
import 'package:my_school/features/online_exam/models/question_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class OnlineExamController extends GetxController {
  final RxBool _isFetching = false.obs;
  final RxList<OnlineExam> _exams = <OnlineExam>[].obs;
  final Rx<OnlineExam?> _currentExam = Rx<OnlineExam?>(null);

  bool get isFetching => _isFetching.value;
  List<OnlineExam> get exams => _exams;
  OnlineExam? get currentExam => _currentExam.value;

  // Setters
  // Safer setter: resolves to the instance in `_exams` whenever possible
  set currentExam(OnlineExam? exam) {
    _currentExam.value = _exams.firstWhereOrNull((e) => e.id == exam?.id) ?? exam;
  }

  @override
  void onInit() {
    super.onInit();
    fetchExams();
  }

  Future<void> refreshExams() async => await fetchExams(refresh: true);

  Future<void> fetchExams({bool refresh = false}) async {
    if (refresh) _exams.clear();

    _isFetching.value = true;

    try {
      final response = await ApiService().request(EndPoints.onlineExams);
      final List<dynamic> exams = response.data['exams'];
      final items = exams.map((e) => OnlineExam.fromJson(e)).toList();
      refresh ? _exams.assignAll(items) : _exams.addAll(items);
    } catch (e) {
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    } finally {
      _isFetching.value = false;
    }
  }

  Future<void> fetchQuestions(int examId) async {
    try {
      final response = await ApiService().request(EndPoints.onlineExamQuestions(examId.toString()));
      final List<dynamic> items = response.data ?? [];

      final questions = items.map((q) => Question.fromJson(q)).toList();
      exams.firstWhereOrNull((e) => e.id == examId)?.questions.assignAll(questions);

      fetchSubmissions(examId);
    } catch (e) {
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
      debugPrint(e.toString());
    } finally {
      _exams.refresh();
      _currentExam.refresh();
    }
  }

  Future<void> fetchSubmissions(int examId) async {
    try {
      final response = await ApiService().request(EndPoints.onlineExamSubmissions(examId.toString()));
      final List<dynamic> submissions = response.data ?? [];

      final exam = _exams.firstWhereOrNull((e) => e.id == examId);
      if (exam == null) return;

      for (final s in submissions) {
        final question = exam.questions.firstWhereOrNull((q) => q.id == s['question_id']);
        if (question == null) continue;

        if (question.type == QuestionType.multipleChoice) {
          final answerString = (s['answer'] ?? '') as String;
          question.studentAnswer = answerString.split('|').map((s) => s.trim()).toList(); // Split the answer string into a list, trimming spaces
        } else {
          question.studentAnswer = s['answer']; // Single choice / descriptive → keep as string
        }
        question.marksObtained = (s['marks'] as num?)?.toDouble() ?? 0.0;
      }
    } catch (e) {
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
      // debugPrint(e.toString());
    } finally {
      _exams.refresh();
      _currentExam.refresh();
    }
  }

  Future<void> fetchCorrectAnswers(int examId) async {
    try {
      final response = await ApiService().request(EndPoints.onlineExamCorrectAnswers(examId.toString()));
      final List<dynamic> answers = response.data ?? [];

      final exam = _exams.firstWhereOrNull((e) => e.id == examId);
      if (exam == null) return;

      for (final ans in answers) {
        final question = exam.questions.firstWhereOrNull((q) => q.id == ans['id']);
        if (question == null) continue;

        final answerString = (ans['answer'] ?? '') as String; // e.g: OptionA or OptionA | OptionB or simple-text
        final correctAnswer = question.type == QuestionType.multipleChoice ? answerString.split('|').map((s) => s.trim()).toList() : answerString;

        question.correctAnswer = correctAnswer;
      }
    } catch (e) {
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
      // debugPrint(e.toString());
    } finally {
      _exams.refresh();
      _currentExam.refresh();
    }
  }

  Future<bool?> submitAnswers() async {
    final exam = currentExam;
    if (exam == null || exam.questions.isEmpty) return null;

    try {
      _isFetching.value = true;

      bool isBlank(dynamic a) => a == null || (a is String && a.trim().isEmpty) || (a is Iterable && a.isEmpty);

      Map<String, dynamic> ansMap(Question q) => {"question_id": q.id, "value": q.studentAnswer};

      final List<Map<String, dynamic>> answers = exam.questions.where((q) => !isBlank(q.studentAnswer)).map(ansMap).toList();

      await ApiService().request(EndPoints.onlineExamSubmit(exam.id.toString()), method: "POST", body: {'answers': answers});

      Alert.success('Submitted', 'Your answers have been submitted');
      return true;
    } catch (e) {
      debugPrint(e.toString());
      Alert.error("Error", e is ApiError ? e.message : AppText.somethingWentWrong);
      return false;
    } finally {
      _isFetching.value = false;
    }
  }
}
