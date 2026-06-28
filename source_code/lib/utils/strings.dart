import 'package:my_school/services/translation_service.dart';

class AppText {
  // static String trf(String key) => key.tr;
  static String trf(String key) => TranslationService.trf(key);

  // App
  static String get appTitle => trf("app_title");
  static String get exitAppTitle => trf("exit_app_title");
  static String get exitAppMessage => trf("exit_app_message");
  static String get yes => trf("yes");
  static String get no => trf("no");

  static String get language => trf("language");
  static String get changeLanguage => trf("change_language");
  static String get selectLanguage => trf("select_language");

  // Onboarding
  static String get onboardingTitle1 => trf("onboarding_title_1");
  static String get onboardingSubtitle1 => trf("onboarding_subtitle_1");
  static String get onboardingTitle2 => trf("onboarding_title_2");
  static String get onboardingSubtitle2 => trf("onboarding_subtitle_2");

  static String get skip => trf("skip");
  static String get submit => trf("submit");
  static String get continueText => trf("continue");
  static String get submittedAt => trf("submitted_at");
  static String get continueAsGuest => trf("continue_as_guest");

  static String get confirm => trf("confirm");
  static String get cancel => trf("cancel");

  static String get question => trf("question");
  static String get previewQuestion => trf("preview_question");
  static String get backToHome => trf("back_to_home");
  static String get preview => trf("preview");
  static String get correctAnswer => trf("correct_answer");
  static String get yourAnswer => trf("your_answer");
  static String get correctAnswers => trf("correct_answers");
  static String get wrongAnswers => trf("wrong_answers");
  static String get skippedAnswers => trf("skipped_answers");
  static String get viewResults => trf("view_results");
  static String get totalQuestions => trf("total_questions");
  static String get totalMarks => trf("total_marks");
  static String get totalAnswered => trf("total_answered");
  static String get totalSkipped => trf("total_skipped");
  static String get marksObtained => trf("marks_obtained");
  static String get notAnswered => trf("not_answered");

  // Auth
  static String get signUp => trf("sign_up");
  static String get signIn => trf("sign_in");
  static String get login => trf("login");
  static String get password => trf("password");
  static String get email => trf("email");
  static String get phone => trf("phone");
  static String get loginTitle => trf("login_title");
  static String get signUpTitle => trf("sign_up_title");
  static String get resetPasswordTitle => trf("reset_password_title");
  static String get forgotPassword => trf("forgot_password");
  static String get noAccountPrompt => trf("no_account_prompt");
  static String get haveAccountPrompt => trf("have_account_prompt");
  static String get signUpWithPhone => trf("sign_up_with_phone");
  static String get loginWithPhone => trf("login_with_phone");
  static String get loginWithPhoneTitle => trf("login_with_phone_title");
  static String get passwordRequired => trf('Vérifier mot de passe');
  static String get passwordMinLength => trf('password_min_length');
  static String get passwordMaxLength => trf('password_max_length');
  static String get passwordComplexity => trf('password_complexity');
  static String get passwordMismatch => trf('password_mismatch');
  static String get emailRequired => trf('email_required');
  static String get emailInvalid => trf('email_invalid');
  static String get phoneRequired => trf('phone_required');
  static String get phoneInvalid => trf('phone_invalid');
  static String get fieldRequired => trf(':field_required');
  static String get loginSuccessful => trf('Authentification avec succés');
  static String get otpSentMessage => trf("enter_the_otp_sent_to_:identifier");
  static String get verify => trf("verify");
  static String get status => trf("status");
  static String get resendCodeTimer => trf("resend_code_in_:seconds_seconds");

  static String get codeNotReceived => trf("code_not_received");
  static String get resendCode => trf("resend_code");

  // Search
  static String get searchForClass => trf("search_for_class");

  // Profile
  static String get loginFailed => trf('Connexion  échoué');
  static String get failed => trf('failed');
  static String get success => trf('success');
  static String get mismatch => trf('Mismatch');
  static String get passwordUpdated => trf('password_updated');
  static String get setNewPassword => trf('set_new_password');
  static String get resetPassword => trf('reset_password');
  static String get newPassword => trf('new_password');
  static String get confirmPassword => trf('confirm_password');
  static String get passwordsNotMatch => trf('passwords_do_not_match');
  static String get failedPasswordUpdate => trf('failed_to_password_updated');
  static String get profile => trf('profile');
  static String get classRoutine => trf('class_routine');
  static String get examination => trf('Calendrier des examens');
  static String get admitCard => trf('admit_card');
  static String get onlineExam => trf('online_exam');
  static String get changePassword => trf('change_password');

  static String get notification => trf('notification');
  static String get allNotificationsRead => trf('all_notifications_read');
  static String get markedAllAsRead => trf('marked_all_as_read');
  static String get info => trf('info');

  static String get notice => trf('notice');
  static String get logout => trf('logout');
  static String get logoutConfirmation => trf('logout_confirmation');
  static String get logoutSuccess => trf('logout_success');
  static String get logoutError => trf('logout_error');

  static String get emailHint => "example@email.com";
  static String get phoneHint => trf("phone_input_hint");
  static String get error => trf("error");
  static String get forgotPasswordTitle => trf("forgot_password_title");
  static String get forgotPasswordSubtitle => trf("forgot_password_subtitle");
  static String get somethingWentWrong => trf("Eurreur s'est produite. Veuillez réessayer.");
  static String get sendResetLink => trf("send_reset_link");
  static String get sendOtp => trf("send_otp");

  static String get invalidOtp => trf("invalid_otp");
  static String get tryAgain => trf("please_try_again");

  static String get changePasswordTitle => trf("change_password_title");
  static String get changePasswordSubtitle => trf("change_password_subtitle");
  static String get changePasswordButton => trf("change_password_button");

  static String get currentPassword => trf("current_password");
  static String get passwordChangedSuccessfully => trf("password_changed_successfully");
  static String get edit => trf("edit");
  static String get name => trf("name");
  static String get mobile => trf("mobile");
  static String get gender => trf("gender");
  static String get religion => trf("religion");
  static String get updateFailed => trf("update_failed");
  static String get update => trf("update");

  static String get teacher => trf("teacher");
  static String get teachers => trf("teachers");

  static String get exp => trf("exp");
  static String get jobSector => trf("job_sector");
  static String get education => trf("education");
  static String get location => trf("location");

  static String get offlineExam => trf("offline_exam");
  static String get subject => trf("subject");
  static String get subjects => trf("subjects");
  static String get syllabus => trf("syllabus");
  static String get dataLoaded => trf("data_loaded");
  static String get timeSchedule => trf("time_schedule");
  static String get noSchedule => trf("Calendrier non disponible");
  static String get classSchedule => trf("class_schedule");

  static String get homework => trf("homework");
  static String get unknown => trf("unknown");
  static String get upcoming => trf("upcoming");
  static String get pending => trf("pending");
  static String get completed => trf("completed");
  static String get dateOver => trf("date_over");

  static String get allStatus => trf("all_status");
  static String get submissionDate => trf("submission_date");
  static String get endDate => trf("end_date");
  static String get startDate => trf("start_date");
  static String get createdBy => trf("created_by");
  static String get attachment => trf("attachment");
  static String get delete => trf('delete');
  static String get message => trf('message');
  static String get view => trf('View');
  static String get attachmentAlreadyExists => trf("existing_attachment");
  static String get showAttachment => trf("show_attachment");
  static String get attachFile => trf('attach_file');
  static String get enterHereHint => trf('enter_:field_here');
  static String get submitHomework => trf('submit_homework');
  static String get submittedSuccessfully => trf("submitted_successfully");
  static String get deletedSuccessfully => trf('deleted_successfully');

  static String get data => trf("data");
  static String get today => trf("today");
  static String get yesterday => trf("yesterday");
  static String get tomorrow => trf("tomorrow");

  static String get noticeBoard => trf("notice_board");
  static String get notifications => trf("notifications");
  static String get marks => trf("marks");
  static String get submission => trf("submission");
  static String get deleteTitle => trf("delete_:item");
  static String get deleteAlertMessage => trf("delete_alert_for_:item"); //  'Are you sure you want to delete this homework submission?'
  static String get noDataFound => trf("no_:data_found");
  static String get noDataAvailable => trf("no_:data_available");

  static String get fees => trf("fees");
  static String get amount => trf("amount");
  static String get date => trf("date");
  static String get dueDate => trf("due_date");
  static String get invoice => trf("invoice");
  static String get paid => trf("paid");
  static String get unpaid => trf("unpaid");
  static String get partial => trf("partial");

  static String get due => trf("due");
  static String get fine => trf("fine");
  static String get note => trf("note");
  static String get method => trf("method");
  static String get payments => trf("payments");

  static String get dormitory => trf("dormitory");
  static String get available => trf("available");
  static String get booked => trf("booked");
  static String get roomNo => trf("room_no");
  static String get cost => trf("cost");
  static String get noOfBed => trf("no_of_bed");

  static String get library => trf("library");
  static String get category => trf("category");
  static String get publisher => trf("publisher");
  static String get edition => trf("edition");
  static String get isbn => trf("isbn");
  static String get all => trf("all");
  static String get author => trf("author");
  static String get bookNo => trf("book_no");
  static String get availability => trf("availability");
  static String get notAvailable => trf("not_available");

  // Online Exam
  static String get duration => trf("duration");
  static String get startAt => trf("start_at");
  static String get endAt => trf("end_at");
  static String get lastDate => trf("last_date");
  static String get startExam => trf("start_exam");
  static String get score => trf("score");
  static String get taken => trf("taken");

  static String get present => trf("present");
  static String get absent => trf("absent");
  static String get late => trf("late");
  static String get halfDay => trf("half_day");
  static String get holiday => trf("holiday");
  static String get attendance => trf("attendance");

  // Days
  static String get sun => trf("sun");
  static String get mon => trf("mon");
  static String get tue => trf("tue");
  static String get wed => trf("wed");
  static String get thu => trf("thu");
  static String get fri => trf("fri");
  static String get sat => trf("sat");

  // Months
  static String get jan => trf("jan");
  static String get feb => trf("feb");
  static String get mar => trf("mar");
  static String get apr => trf("apr");
  static String get may => trf("may");
  static String get jun => trf("jun");
  static String get jul => trf("jul");
  static String get aug => trf("aug");
  static String get sep => trf("sep");
  static String get oct => trf("oct");
  static String get nov => trf("nov");
  static String get dec => trf("dec");

  static String get selectMonthYear => trf("select_month_year");

  static String get time => trf("time");
  static String get room => trf("room");

  static String get transport => trf("transport");
  static String get pickupPoint => trf("pickup_point");
  static String get assignedVehicle => trf("assigned_vehicle");
  static String get regNo => trf("reg_no");
  static String get capacity => trf("capacity");
  static String get driverInformation => trf("driver_information");
  static String get contact => trf("contact");
  static String get license => trf("license");
}


/**
 * Uses example

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExampleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(AppText.login),        
      ],
    );
  }
}

*/