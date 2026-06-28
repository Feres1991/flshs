import 'package:intl/intl.dart';
import 'package:my_school/utils/strings.dart';

/// Format: Aug 18, 2025
String formatDate(DateTime dt) {
  return DateFormat("MMM d, yyyy").format(dt);
}

/// Format: Aug 18, 2025 - 10:30 AM
String formatDateTime(DateTime dt) {
  // return DateFormat("MMM d, yyyy - hh:mm a").format(dt);
  final dayPart = friendlyDate(dt);
  final timePart = DateFormat("hh:mm a").format(dt);
  return "$dayPart - $timePart";
}

/// Format: 10:30 AM
String formatTime(DateTime dt) {
  return DateFormat("hh:mm a").format(dt);
}

/// Format: Today, Yesterday, Tomorrow, or formatted date
String friendlyDate(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final inputDate = DateTime(dt.year, dt.month, dt.day);

  return switch (true) {
    _ when inputDate == today => AppText.today,
    _ when inputDate == today.add(const Duration(days: 1)) => AppText.tomorrow,
    _ when inputDate == today.subtract(const Duration(days: 1)) => AppText.yesterday,
    _ => formatDate(dt),
  };
}

/// Formats a [Duration] according to a pattern.
/// Supported tokens:
/// - d  : days
/// - dd : days (2-digit)
/// - H  : total hours
/// - HH : total hours (2-digit)
/// - h  : hours within a day
/// - hh : hours within a day (2-digit)
/// - mm : minutes (2-digit)
/// - ss : seconds (2-digit)
String formatDuration(Duration d, {String? pattern}) {
  final days = d.inDays;
  final totalHours = d.inHours;
  final hoursWithinDay = d.inHours % 24;
  final minutes = d.inMinutes % 60;
  final seconds = d.inSeconds % 60;

  String applyPad(int value) => value.toString().padLeft(2, '0');

  if (pattern == null) {
    return switch (true) {
      _ when days > 0 => '${days}d ${applyPad(hoursWithinDay)}:${applyPad(minutes)}:${applyPad(seconds)}',
      _ when totalHours > 0 => '${applyPad(totalHours)}:${applyPad(minutes)}:${applyPad(seconds)}',
      _ => '${applyPad(minutes)}:${applyPad(seconds)} min',
    };
  }

  return pattern
      .replaceAll("dd", days.toString().padLeft(2, '0'))
      .replaceAll("d", days.toString())
      .replaceAll("HH", totalHours.toString().padLeft(2, '0'))
      .replaceAll("H", totalHours.toString())
      .replaceAll("hh", hoursWithinDay.toString().padLeft(2, '0'))
      .replaceAll("h", hoursWithinDay.toString())
      .replaceAll("mm", minutes.toString().padLeft(2, '0'))
      .replaceAll("ss", seconds.toString().padLeft(2, '0'));
}
