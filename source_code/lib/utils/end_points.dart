class EndPoints {
  static const String baseUrl = 'https://flshs.scolarite.backcresus-institut.ovh/api'; // Base URL for the API

  // Paramètres statiques pour l'authentification
  static const int anneeId = 4;
  static const String apiPassword = '3KbmGc5tZhuDbPtb';
  static const int compte = 3; // Statique pour le profil étudiant
  static const int role = 3; // Statique pour le profil étudiant

  static const String appSlider = '$baseUrl/app/slider';
  static const String appSettings = '$baseUrl/app/settings';

  // Language
  static const String appLanguages = '$baseUrl/languages';
  static String appLanguage(String langCode) => '$baseUrl/languages/$langCode';
  static String translations(String langCode) => '$baseUrl/languages/$langCode/translations';

  static const String login = '$baseUrl/login'; // Login endpoint
  static const String loginWithPhone = '$baseUrl/login-with-phone'; // Phone Login endpoint
  static const String refreshToken = '$baseUrl/login/refresh'; // Login refresh endpoint

  static const String dashboard = '$baseUrl/student/dashboard';

  static const String profile = '$baseUrl/profile';
  static const String profileUpdate = '$baseUrl/profile/update';
  static const String updateAvatar = '$baseUrl/profile/update-avatar';

  // Endpoint backend pour les données complètes de l'étudiant
  static const String etudiantById = '$baseUrl/etudiant/get_by_id';
  static const String anneUniversitaire = '$baseUrl/annee/select';

  static const String sendOtp = '$baseUrl/send-otp';
  static const String verifyOtp = '$baseUrl/verify-otp';
  static const String resetPassword = '$baseUrl/reset-password';
  static const String changePassword = '$baseUrl/change-password';

  static const String teachers = '$baseUrl/student/teachers';
  static const String subjects = '$baseUrl/student/assigned-subjects';

  static const String classRoutine = '$baseUrl/student/routine/class';
  static const String examRoutine = '$baseUrl/student/routine/exam';

  // Emploi du temps backend
  static const String emploiByEtudiant = '$baseUrl/emploi/get_emploi_by_etudiant';

  // Calendrier des examens backend
  static const String calendrierExamen = '$baseUrl/examen/final/calendrier_examen';

  static const String homeworks = '$baseUrl/student/homeworks';
  static String homeworkSubmission(String id) => '$baseUrl/student/homeworks/$id/submission'; // use for submit or delete with method post or delete

  static const String notices = '$baseUrl/notices'; // GET list
  static const String fees = '$baseUrl/student/fees'; // GET list

  static const String conveyanceFees = '$baseUrl/student/transport/fees/conveyance'; // GET list
  static const String assignedVehicle = '$baseUrl/student/transport/assigned-vehicle';
  static const String assignedPath = '$baseUrl/student/transport/assigned-path';
  static const String assignedPickupLocation = '$baseUrl/student/transport/assigned-pickup-location';

  // Notification Endpoints
  static const String notifications = '$baseUrl/notifications'; // GET list
  static String notificationRead(String id) => '$baseUrl/notifications/$id/read'; // POST to mark one as read
  static const String notificationReadAll = '$baseUrl/notifications/read-all'; // POST to mark all as read
  static String notificationDelete(String id) => '$baseUrl/notifications/$id'; // DELETE to remove a notification

  static const String dormitoryRooms = '$baseUrl/dormitory/rooms'; // GET list

  // library
  static const String bookCategories = '$baseUrl/library/book-categories'; // GET list
  static const String libraryBooks = '$baseUrl/library/books'; // GET list
  static const String libraryMyBooksIssues = '$baseUrl/library/my-issues'; // GET list

  // Online exams
  static const String onlineExams = '$baseUrl/student/online-exams'; // GET list
  static String onlineExamStart(String id) => '$baseUrl/student/online-exams/$id/start'; // GET start an exam
  static String onlineExamSubmit(String id) => '$baseUrl/student/online-exams/$id/submit'; // POST
  static String onlineExamQuestions(String id) => '$baseUrl/student/online-exams/$id/questions'; // GET students submissions of an exam
  static String onlineExamSubmissions(String id) => '$baseUrl/student/online-exams/$id/submissions'; // GET students submissions of an exam
  static String onlineExamCorrectAnswers(String id) => '$baseUrl/student/online-exams/$id/correct-answers'; // GET correct-answer of question of an exam when completed

  static const String holidays = '$baseUrl/calender/holidays'; // GET list
  static const String attendance = '$baseUrl/student/attendance'; // GET list . can pass param month_year as 2005-09 else server will detect current month as default

  // Demandes en ligne
  static const String demandesList = '$baseUrl/etudiant/demande/list'; // POST list des demandes
  static const String demandesCreate = '$baseUrl/etudiant/demande/add'; // POST créer une demande
  static const String demandesCancel = '$baseUrl/demandes/cancel'; // DELETE annuler une demande

  // Résultats d'examens
  static String resultatsPDF(int etudiantId, int semestreId, int anneeId) =>
      '$baseUrl/impression_group_shedule_etudiant/$etudiantId/$semestreId/$anneeId';
}
