// lib/features/class_routine/class_schedule_item.dart

class ClassScheduleModel {
  final int id;
  final String day;
  final String subject;
  final String teacher;
  final String room;
  final String start;
  final String end;

  ClassScheduleModel({
    required this.id,
    required this.day,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.start,
    required this.end,
  });

  /// Convertit les noms de jours français en anglais
  static String _convertDayToEnglish(String jour) {
    const map = {
      'Lun': 'Monday',
      'Mar': 'Tuesday',
      'Mer': 'Wednesday',
      'Jeu': 'Thursday',
      'Ven': 'Friday',
      'Sam': 'Saturday',
      'Dim': 'Sunday',
    };
    return map[jour] ?? jour;
  }

  /// Parse le format API backend complexe et crée une liste de ClassScheduleModel
  static List<ClassScheduleModel> fromBackendApi(Map<String, dynamic> emploiData) {
    List<ClassScheduleModel> schedules = [];

    // Récupérer les quarts (créneaux horaires)
    final quarts = emploiData['quarts'] as List? ?? [];
    final Map<int, String> quartsMap = {};

    for (var quart in quarts) {
      quartsMap[quart['id_quart']] = quart['label_quart'];
    }

    // Parcourir les jours
    final jours = emploiData['jours'] as List? ?? [];

    for (var jour in jours) {
      final labelJour = jour['label_jour'] as String;
      final dayEnglish = _convertDayToEnglish(labelJour);
      final seances = jour['seances'] as List? ?? [];

      for (var seance in seances) {
        final options = seance['options'] as List? ?? [];

        // Si la séance a des options (cours), créer un ClassScheduleModel
        if (options.isNotEmpty) {
          for (var option in options) {
            final idQuart = option['id_quart'] as int;
            final timeLabel = quartsMap[idQuart] ?? '';

            // Extraire l'heure de début et de fin
            final times = _parseTimeLabel(timeLabel);

            schedules.add(ClassScheduleModel(
              id: option['id_seance'] ?? 0,
              day: dayEnglish,
              subject: option['label_matiere'] ?? '',
              teacher: option['label_enseignant'] ?? '',
              room: option['label_salle'] ?? '',
              start: times['start'] ?? timeLabel,
              end: times['end'] ?? timeLabel,
            ));
          }
        }
      }
    }

    return schedules;
  }

  /// Parse un label de temps comme "8h:30-9h" en start et end
  static Map<String, String> _parseTimeLabel(String label) {
    if (label.contains('-')) {
      final parts = label.split('-');
      return {
        'start': _normalizeTime(parts[0].trim()),
        'end': _normalizeTime(parts[1].trim()),
      };
    }
    return {'start': label, 'end': label};
  }

  /// Normalise le format d'heure : "8h:30" -> "08:30"
  static String _normalizeTime(String time) {
    // Remplacer 'h' par ':'
    time = time.replaceAll('h', ':');

    // Si format "8:" -> "08:00"
    if (time.endsWith(':')) {
      time = time + '00';
    }

    // Si format "8:30" -> "08:30"
    final parts = time.split(':');
    if (parts.length == 2) {
      final hour = parts[0].padLeft(2, '0');
      final minute = parts[1].padLeft(2, '0');
      return '$hour:$minute';
    }

    return time;
  }

  factory ClassScheduleModel.fromJson(Map<String, dynamic> json) {
    return ClassScheduleModel(
      id: json['id'] ?? 0,
      day: json['day'] ?? '',
      subject: json['subject'] ?? '',
      teacher: json['teacher'] ?? '',
      room: json['room'] ?? '',
      start: json['start'] ?? '',
      end: json['end'] ?? '',
    );
  }
}
