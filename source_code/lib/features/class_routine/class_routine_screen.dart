import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_school/features/class_routine/class_routine_controller.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/features/class_routine/class_schedule.dart';
import 'package:my_school/widgets/no_data.dart';

class ClassRoutineScreen extends StatefulWidget {
  ClassRoutineScreen({super.key});

  @override
  State<ClassRoutineScreen> createState() => _ClassRoutineScreenState();
}

class _ClassRoutineScreenState extends State<ClassRoutineScreen> {
  final controller = Get.put(ClassRoutineController());
  bool _isLocaleInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeLocale();
    controller.selectedDate = DateTime.now();
  }

  Future<void> _initializeLocale() async {
    await initializeDateFormatting('fr_FR', null);
    if (mounted) {
      setState(() {
        _isLocaleInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLocaleInitialized) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Emploi journalier',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            Container(
              width: 50.w,
              height: 50.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/facSfax.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Educa.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Obx(() {
          if (!_isLocaleInitialized) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          return Column(
            children: [
              _buildHeader(),
              _buildTimeScheduleLabel(),
              _buildScheduleList(),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: REdgeInsets.symmetric(horizontal: 16, vertical: 16).r,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
      ),
      child: Column(
        spacing: 16.h,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: controller.preMonth,
                child: Padding(
                  padding: REdgeInsets.all(8),
                  child: Icon(Icons.chevron_left, color: AppColors.primary, size: 24.sp),
                ),
              ),
              SizedBox(width: 16.w),
              Text(
                DateFormat("MMMM yyyy", "fr_FR").format(controller.selectedDate),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
              SizedBox(width: 16.w),
              InkWell(
                onTap: controller.nextMonth,
                child: Padding(
                  padding: REdgeInsets.all(8),
                  child: Icon(Icons.chevron_right, color: AppColors.primary, size: 24.sp),
                ),
              ),
            ],
          ),
          _buildDateSelector(),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    final today = controller.selectedDate;
    final start = today.subtract(Duration(days: today.weekday - 1));
    final days = List.generate(7, (i) => start.add(Duration(days: i)));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8.w,
        children: days.map((date) {
          final isSelected = DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(controller.selectedDate);

          return GestureDetector(
            onTap: () => controller.selectedDate = date,
            child: Container(
              width: 52.w,
              height: 56.h,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E', 'fr_FR').format(date).substring(0, 3),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTimeScheduleLabel() {
    return Padding(
      padding: REdgeInsets.only(left: 16, top: 20, bottom: 8).r,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Emploi du temps',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.secondary,
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleList() {
    if (controller.isLoading) return const Expanded(child: Center(child: CircularProgressIndicator()));

    final schedules = controller.filteredSchedules;

    return Expanded(
      child: Padding(
        padding: REdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: schedules.isEmpty
            ? NoData(message: AppText.noSchedule)
            : SingleChildScrollView(
                child: Column(
                  children: List.generate(schedules.length, (index) {
                    final item = schedules[index];
                    return ClassSchedule(
                      start: _formatTime(item.start),
                      end: _formatTime(item.end),
                      subject: item.subject,
                      room: item.room,
                      teacher: item.teacher,
                    );
                  }),
                ),
              ),
      ),
    );
  }

  String _formatTime(String timeStr) {
    try {
      final parsed = DateFormat('HH:mm:ss').parse(timeStr);
      return DateFormat('hh:mm a').format(parsed);
    } catch (_) {
      return timeStr;
    }
  }
}
