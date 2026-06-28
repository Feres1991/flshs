import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_school/theme/app_colors.dart';

const String favicon = 'assets/images/app_icon.png';
const String logoDark = 'assets/images/facSfax.png';
const String logoLight = 'assets/images/facSfax.png';

const String avatarPlaceholder = 'assets/images/avatar_placeholder.png';

class IconPath {
  static const String avatarPlaceholder = 'assets/icons/avatar_placeholder.svg';

  static const String back = 'assets/icons/back.svg';
  static const String left = 'assets/icons/arrow_left.svg';
  static const String right = 'assets/icons/arrow_right.svg';
  static const String up = 'assets/icons/arrow_up.svg';
  static const String down = 'assets/icons/arrow_down.svg';
  static const String envelope = 'assets/icons/envelope.svg';
  static const String lock = 'assets/icons/lock.svg';
  static const String eye = 'assets/icons/eye.svg';
  static const String phone = 'assets/icons/phone.svg';
  static const String people = 'assets/icons/people.svg';
  static const String bell = 'assets/icons/bell.svg';
  static const String bin = 'assets/icons/bin.svg';
  static const String search = 'assets/icons/search.svg';
  static const String user = 'assets/icons/user.svg';
  static const String menu = 'assets/icons/menu.svg';
  static const String home = 'assets/icons/home.svg';
  static const String edit = 'assets/icons/edit.svg';
  static const String download = 'assets/icons/download.svg';
  static const String car = 'assets/icons/car.svg';
  static const String logout = 'assets/icons/logout.svg';

  static const String dormitory = 'assets/icons/dormitory.svg';
  static const String library = 'assets/icons/library.svg';
  static const String notice = 'assets/icons/notice_board.svg';
  static const String onlineExam = 'assets/icons/online_exam.svg';
  static const String fees = 'assets/icons/fees.svg';
  static const String attendance = 'assets/icons/attendance.svg';
  static const String examination = 'assets/icons/examination.svg';
  static const String homework = 'assets/icons/homework.svg';
  static const String classRoutine = 'assets/icons/class_routine.svg';
  static const String teacher = 'assets/icons/teacher.svg';
  static const String subject = 'assets/icons/subjects.svg';
  static const String transport = 'assets/icons/transport.svg';
}

class Img {
  static const Widget _fallbackImage = Icon(Icons.broken_image, color: Colors.grey);

  static SvgPicture svg(String assetPath, {double? width, double? height, Color? color, BoxFit fit = BoxFit.contain}) {
    final colorFilter = color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null;

    return SvgPicture.asset(assetPath, width: width, height: height, colorFilter: colorFilter, fit: fit);
  }

  static Image asset(String assetPath, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    return Image.asset(assetPath, width: width, height: height, fit: fit);
  }

  static Image file(String filePath, {double? width, double? height, BoxFit fit = BoxFit.cover}) {
    return Image.file(File(filePath), width: width, height: height, fit: fit);
  }

  static Image network(String url, {double? width, double? height, BoxFit fit = BoxFit.cover, ImageErrorWidgetBuilder? errorBuilder}) {
    return Image.network(url, width: width, height: height, fit: fit, errorBuilder: errorBuilder ?? (_, __, ___) => _fallbackImage);
  }

  static SvgPicture icon(String svgAssetPath, {double? size = 20, Color? color = AppColors.primary}) {
    return svg(svgAssetPath, width: size, height: size, color: color, fit: BoxFit.contain);
  }
}
