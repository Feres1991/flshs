/// Modèle pour le calendrier des examens
class CalendrierExamenModel {
  final String specialite;
  final List<JourExamen> surveillance;

  CalendrierExamenModel({
    required this.specialite,
    required this.surveillance,
  });

  factory CalendrierExamenModel.fromJson(Map<String, dynamic> json) {
    return CalendrierExamenModel(
      specialite: json['specialite'] ?? '',
      surveillance: (json['surveillance'] as List?)
              ?.map((e) => JourExamen.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'specialite': specialite,
      'surveillance': surveillance.map((e) => e.toJson()).toList(),
    };
  }
}

/// Modèle pour un jour d'examen
class JourExamen {
  final String date;
  final String jour;
  final List<DetailExamen> detail;

  JourExamen({
    required this.date,
    required this.jour,
    required this.detail,
  });

  factory JourExamen.fromJson(Map<String, dynamic> json) {
    return JourExamen(
      date: json['date'] ?? '',
      jour: json['jour'] ?? '',
      detail: (json['detail'] as List?)
              ?.map((e) => DetailExamen.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'jour': jour,
      'detail': detail.map((e) => e.toJson()).toList(),
    };
  }
}

/// Modèle pour le détail d'un examen
class DetailExamen {
  final String matiere;
  final String quart;
  final String salle;

  DetailExamen({
    required this.matiere,
    required this.quart,
    required this.salle,
  });

  factory DetailExamen.fromJson(Map<String, dynamic> json) {
    return DetailExamen(
      matiere: json['matiere'] ?? '',
      quart: json['quart'] ?? '',
      salle: json['salle'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'matiere': matiere,
      'quart': quart,
      'salle': salle,
    };
  }
}

