class AnneeUniversitaireModel {
  final int value;
  final String label;

  AnneeUniversitaireModel({
    required this.value,
    required this.label,
  });

  factory AnneeUniversitaireModel.fromJson(Map<String, dynamic> json) {
    return AnneeUniversitaireModel(
      value: json['value'],
      label: json['label'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnneeUniversitaireModel &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

class AnneeUniversitaireResponse {
  final List<AnneeUniversitaireModel> listAnnee;
  final List<AnneeUniversitaireModel> currentAnnee;

  AnneeUniversitaireResponse({
    required this.listAnnee,
    required this.currentAnnee,
  });

  factory AnneeUniversitaireResponse.fromJson(Map<String, dynamic> json) {
    final anneeData = json['Annee'][0];

    return AnneeUniversitaireResponse(
      listAnnee: (anneeData['ListAnnee'] as List)
          .map((item) => AnneeUniversitaireModel.fromJson(item))
          .toList(),
      currentAnnee: (anneeData['CurrentAnnee'] as List)
          .map((item) => AnneeUniversitaireModel.fromJson(item))
          .toList(),
    );
  }
}

