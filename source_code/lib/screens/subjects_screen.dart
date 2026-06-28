import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/models/subject.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/no_data.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  List<Subject> subjects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSubjects();
  }

  Future<void> fetchSubjects() async {
    try {
      final res = await ApiService().request(EndPoints.subjects);
      subjects = (res.data as List).map((e) => Subject.fromJson(e)).toList();
    } catch (e) {
      Alert.error(AppText.error, e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(AppText.subjects), backgroundColor: AppColors.bg),
      body: _body(),
    );
  }

  Widget _body() {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    if (subjects.isEmpty) return NoData(message: AppText.noDataFound.replaceAll(':data', AppText.subjects));

    return _subjectList();
  }

  Widget _subjectList() {
    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 20.h, top: 10.h),
      padding: EdgeInsets.all(16.w),
      decoration: AppStyles.box(),
      child: ListView.separated(
        itemCount: subjects.length,
        separatorBuilder: (_, __) => Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Divider(height: 1, color: AppColors.border),
        ),
        itemBuilder: (_, index) {
          final subject = subjects[index];
          return _listItem(subject);
        },
      ),
    );
  }

  Widget _listItem(Subject subject) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left side — Subject name + Teacher
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subject.name, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
            if (subject.teacher?.name != null) ...[
              SizedBox(height: 2.h),
              Text(subject.teacher!.name, style: AppStyles.smallText),
            ],
          ],
        ),

        // Right side — Subject type
        Text(subject.type, style: AppStyles.font(weight: FontWeight.w500, color: AppColors.primary)),
      ],
    );
  }
}
