import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_school/features/attendance/attendance_status_enum.dart';
import 'package:my_school/features/attendance/models/attendance_model.dart';
import 'package:my_school/features/attendance/models/holiday_model.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/utils/api_error.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/strings.dart';

class AttendanceController extends GetxController {
  final RxBool _isLoading = false.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;
  final RxList<AttendanceModel> _attendanceRecords = <AttendanceModel>[].obs;
  final RxList<HolidayModel> _holidays = <HolidayModel>[].obs;

  // Getters
  bool get isLoading => _isLoading.value;
  DateTime get selectedDate => _selectedDate.value;
  List<AttendanceModel> get attendanceRecords => _attendanceRecords;
  List<HolidayModel> get holidays => _holidays;

  String get selectedMonthYear => DateFormat('MMM yyyy').format(selectedDate);

  // Computed Getters for statistics
  int get presentCount => _attendanceRecords.where((e) => e.status == AttendanceStatus.present).length;
  int get absentCount => _attendanceRecords.where((e) => e.status == AttendanceStatus.absent).length;
  int get lateCount => _attendanceRecords.where((e) => e.status == AttendanceStatus.late).length;
  int get halfDayCount => _attendanceRecords.where((e) => e.status == AttendanceStatus.halfDay).length;
  int get holidayCount {
    final daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    int holidayCount = 0;
    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(selectedDate.year, selectedDate.month, i);
      if (_holidays.any((h) => h.isDateInHoliday(date))) {
        holidayCount++;
      }
    }
    return holidayCount;
  }

  int statusCount(AttendanceStatus status) => switch (status) {
        AttendanceStatus.present => presentCount,
        AttendanceStatus.absent => absentCount,
        AttendanceStatus.late => lateCount,
        AttendanceStatus.halfDay => halfDayCount,
        AttendanceStatus.holiday => holidayCount,
        AttendanceStatus.unknown => 0,
      };

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  void changeMonth(DateTime newDate) {
    _selectedDate.value = newDate;
    fetchData();
  }

  void fetchData() {
    fetchAttendance();
    fetchHolidays();
  }

  Future<void> fetchAttendance() async {
    try {
      final monthYear = DateFormat('yyyy-MM').format(selectedDate);
      final params = {'month_year': monthYear};
      final uri = Uri.parse(EndPoints.attendance).replace(queryParameters: params);
      final response = await ApiService().request(uri.toString());

      final List data = response.data;
      _attendanceRecords.value = data.map((e) => AttendanceModel.fromJson(e)).toList();
    } catch (e) {
      _attendanceRecords.clear();
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }

  Future<void> fetchHolidays() async {
    try {
      final from = DateFormat('yyyy-MM-dd').format(DateTime(selectedDate.year, selectedDate.month, 1));
      final to = DateFormat('yyyy-MM-dd').format(DateTime(selectedDate.year, selectedDate.month + 1, 0));
      final params = {'from': from, 'to': to};
      final uri = Uri.parse(EndPoints.holidays).replace(queryParameters: params);
      final response = await ApiService().request(uri.toString());

      final List data = response.data;
      _holidays.value = data.map((e) => HolidayModel.fromJson(e)).toList();
    } catch (e) {
      _holidays.clear();
      Alert.error(AppText.error, e is ApiError ? e.message : AppText.somethingWentWrong);
    }
  }

  Future<void> refreshData() async {
    _isLoading.value = true;
    await Future.wait([fetchAttendance(), fetchHolidays()]);
    _isLoading.value = false;
  }

  AttendanceStatus getStatusForDate(DateTime date) {
    // Check attendance records first
    var status = _attendanceRecords.firstWhereOrNull((e) => e.date == date)?.status;

    // If not found, check holidays
    if (status == null) {
      final holiday = _holidays.firstWhereOrNull((e) => e.isDateInHoliday(date));
      status = holiday != null ? AttendanceStatus.holiday : AttendanceStatus.unknown;
    }

    return status;
  }
}
