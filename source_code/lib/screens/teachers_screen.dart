import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/models/teacher.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/user_avatar.dart';
import 'package:my_school/theme/app_colors.dart';

class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key});

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  List<Teacher> teachers = [];
  bool isLoading = true;
  int expandedIndex = -1;

  @override
  void initState() {
    super.initState();
    loadTeachers();
  }

  Future<void> loadTeachers() async {
    try {
      final res = await ApiService().request(EndPoints.teachers);
      final List<dynamic> data = res.data;

      setState(() {
        teachers = data.map((e) => Teacher.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      Alert.error(AppText.error, e.toString());
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.teachers, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: EdgeInsets.all(12.w),
              itemCount: teachers.length,
              itemBuilder: (context, index) {
                final t = teachers[index];
                final isExpanded = expandedIndex == index;

                return GestureDetector(
                  onTap: () {
                    setState(() => expandedIndex = isExpanded ? -1 : index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: AppStyles.box().copyWith(border: Border.all(color: isExpanded ? AppColors.primary.withAlpha(150) : AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UserAvatar(imageUrl: t.image, size: 45.sp),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.name, style: AppStyles.font(size: 14.sp, weight: FontWeight.w600)),
                                  SizedBox(height: 2.h),
                                  Text(
                                    t.designation ?? AppText.teacher,
                                    style: AppStyles.font(size: 12.sp, color: AppColors.secondary),
                                  ),
                                  SizedBox(height: 4.h),
                                  if (t.experience != null)
                                    Text(
                                      '${AppText.exp}: ${t.experience}',
                                      style: AppStyles.font(size: 11.sp, color: AppColors.secondary),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: Colors.grey[700],
                            ),
                          ],
                        ),
                        if (isExpanded) ...[
                          SizedBox(height: 5.h),
                          Divider(color: Colors.grey[300]),
                          SizedBox(height: 5.h),
                          if (t.department != null) _buildInfoRow(AppText.jobSector, t.department!),
                          if (t.education != null) _buildInfoRow(AppText.education, t.education!),
                          if (t.email != null) _buildInfoRow(AppText.email, t.email!),
                          if (t.mobile != null) _buildInfoRow(AppText.phone, t.mobile!),
                          if (t.address != null) _buildInfoRow(AppText.location, t.address!),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: '$title: ', style: AppStyles.font(weight: FontWeight.w600)),
            TextSpan(text: value, style: AppStyles.font(color: AppColors.secondary)),
          ],
        ),
      ),
    );
  }
}
