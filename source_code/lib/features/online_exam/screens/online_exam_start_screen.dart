import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/online_exam/models/online_exam_model.dart';
import 'package:my_school/features/online_exam/models/question_model.dart';
import 'package:my_school/features/online_exam/online_exam_controller.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/utils/date_utils.dart';

class OnlineExamStartScreen extends StatefulWidget {
  final OnlineExam exam;

  const OnlineExamStartScreen(this.exam, {super.key});

  @override
  State<OnlineExamStartScreen> createState() => _OnlineExamStartScreenState();
}

class _OnlineExamStartScreenState extends State<OnlineExamStartScreen> {
  final controller = Get.find<OnlineExamController>();
  late PageController _pageController;
  late Duration _timeRemaining;
  int _currentIndex = 0;
  Timer? _timer;
  bool waiting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.currentExam = widget.exam;
      setState(() => waiting = true);
      await controller.fetchQuestions(widget.exam.id);
      setState(() => waiting = false);
    });
    _timeRemaining = widget.exam.remainingDuration;
    startTimer();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeRemaining.inSeconds > 0) {
        setState(() {
          _timeRemaining = _timeRemaining - const Duration(seconds: 1);
        });
      } else {
        _timer?.cancel();
        _autoSubmitOnTimeUp();
      }
    });
  }

  Future<void> submit() async {
    bool? submitted = await controller.submitAnswers();
    if (mounted && submitted!) Navigator.of(context).pop(true);
  }

  Future<void> _autoSubmitOnTimeUp() async => await submit(); // Disable interactions if needed and submit

  @override
  Widget build(BuildContext context) {
    final exam = controller.currentExam;
    if (exam == null) return const Center(child: Text('No exam found'));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100.0),
        child: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(widget.exam.title, style: AppStyles.titleText.copyWith(color: Colors.white)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(40.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Obx(() => Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${AppText.question}: ${_currentIndex + 1}/${controller.currentExam?.questions.length ?? 0}', style: AppStyles.bodyText.copyWith(color: Colors.white)),
                          Text(formatDuration(_timeRemaining), style: AppStyles.bodyText.copyWith(color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (controller.currentExam?.questions.isNotEmpty ?? false) _progressIndicator(),
                    ],
                  )),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (waiting) return const Center(child: CircularProgressIndicator());

        if (exam.questions.isEmpty) return const Center(child: Text('No questions found'));

        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: exam.questions.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final question = exam.questions[index];
                  return _buildQuestionCard(question, index);
                },
              ),
            ),
            _buildNavigation(),
          ],
        );
      }),
    );
  }

  Widget _progressIndicator() {
    return LinearProgressIndicator(
      value: (_currentIndex + 1) / (controller.currentExam!.questions.length),
      backgroundColor: Colors.white.withAlpha(100),
      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
    );
  }

  Widget _buildQuestionCard(Question question, int index) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${index + 1}. ${question.title}', style: AppStyles.titleText),
          const SizedBox(height: 24),
          if (question.type == QuestionType.descriptive)
            TextFormField(
              key: ValueKey('q_${question.id}'), // stable identity
              initialValue: question.studentAnswer as String? ?? '',
              maxLines: 5,
              decoration: AppStyles.input(hint: 'Write your answer here'),
              onChanged: (v) => question.studentAnswer = v,
            )
          else if (question.options != null)
            ...question.options!.map((option) => _buildOption(option, question)),
        ],
      ),
    );
  }

  Widget _buildOption(String option, Question question) {
    final current = question.studentAnswer;
    final bool isSelected = current == option || (current is List && current.contains(option));

    return GestureDetector(
      onTap: () {
        setState(() {
          if (question.type == QuestionType.singleChoice) {
            question.studentAnswer = option;
          } else if (question.type == QuestionType.multipleChoice) {
            final list = (current is List) ? current : <String>[];
            isSelected ? list.remove(option) : list.add(option);
            question.studentAnswer = list;
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2 : 1),
        ),
        child: Row(
          children: [
            if (question.type == QuestionType.singleChoice)
              Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: AppColors.primary)
            else
              Icon(isSelected ? Icons.check_box : Icons.check_box_outline_blank, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(child: Text(option, style: AppStyles.bodyText)),
          ],
        ),
      ),
    );
  }

  // Navigation
  bool get _hasPrevQ => _currentIndex > 0;
  bool get _hasNextQ => _currentIndex < (controller.currentExam?.questions.length ?? 0) - 1;
  // Future<void>? goPrev() => _hasPrevQ ? _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease) : null;
  // Future<void>? goNext() => _hasNextQ ? _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease) : null;

  Future<void>? goNext() {
    if (!_hasNextQ) return null;
    FocusScope.of(context).unfocus();
    return _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
  }

  Future<void>? goPrev() {
    if (!_hasPrevQ) return null;
    FocusScope.of(context).unfocus();
    return _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
  }

  Widget _buildNavigation() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            spacing: 16,
            children: [
              if (_hasPrevQ) Expanded(child: AppLabel("Previous", padding: EdgeInsets.symmetric(vertical: 16), light: true, onTap: goPrev)),
              if (_hasNextQ) Expanded(child: AppLabel("Next", padding: EdgeInsets.symmetric(vertical: 16), onTap: goNext)),
            ],
          ),
          const SizedBox(height: 16),
          if (_hasNextQ) TextButton(onPressed: goNext, child: Text('Skip Question', style: AppStyles.bodyText.copyWith(color: AppColors.grey))),
          if (!_hasNextQ) SizedBox(width: double.infinity, child: AppLabel(AppText.submit, padding: EdgeInsets.symmetric(vertical: 16), onTap: submit)),
          //  SizedBox(width: double.infinity, child: AppLabel(AppText.submit, padding: EdgeInsets.symmetric(vertical: 16), onTap: submit)),
        ],
      ),
    );
  }
}
