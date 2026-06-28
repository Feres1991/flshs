class User {
  int? id;
  String? name;
  String? email;
  String? cin;
  int? idEtudiant;
  int? active;
  int? anneeId;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? apiToken;
  int? niveauId;
  int? cycleId;

  // Champs supplémentaires pour compatibilité
  String? mobile;
  DateTime? birthDate;
  String? gender;
  String? religion;
  String? imageUrl;
  UserType? type;

  // Nouveaux champs de l'API backend
  String? nom;
  String? nomAr;
  String? prenom;
  String? prenomAr;
  String? numeroInscription;
  String? lieuNaissance;
  String? telephone;
  String? photo;
  String? cycleLabel;
  String? niveauLabel;
  String? specialiteLabel;
  List<String>? groupsTd;

  @override
  String toString() {
    return 'User{id: $id, name: $name, email: $email, cin: $cin, idEtudiant: $idEtudiant, active: $active, anneeId: $anneeId, createdAt: $createdAt, updatedAt: $updatedAt, deletedAt: $deletedAt, apiToken: $apiToken, niveauId: $niveauId, cycleId: $cycleId, mobile: $mobile, birthDate: $birthDate, gender: $gender, religion: $religion, imageUrl: $imageUrl, type: $type, nom: $nom, nomAr: $nomAr, prenom: $prenom, prenomAr: $prenomAr, numeroInscription: $numeroInscription, lieuNaissance: $lieuNaissance, telephone: $telephone, photo: $photo, cycleLabel: $cycleLabel, niveauLabel: $niveauLabel, specialiteLabel: $specialiteLabel, groupsTd: $groupsTd}';
  }

  /// Constructor for User class
  User({
    this.id,
    this.name,
    this.email,
    this.cin,
    this.idEtudiant,
    this.active,
    this.anneeId,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.apiToken,
    this.niveauId,
    this.cycleId,
    this.mobile,
    this.birthDate,
    this.gender,
    this.religion,
    this.imageUrl,
    this.type,
    this.nom,
    this.nomAr,
    this.prenom,
    this.prenomAr,
    this.numeroInscription,
    this.lieuNaissance,
    this.telephone,
    this.photo,
    this.cycleLabel,
    this.niveauLabel,
    this.specialiteLabel,
    this.groupsTd,
  });

  /// Creates a User object from a JSON map
  factory User.fromJson(Map<String, dynamic> json) {
    // Gestion de deux formats possibles :
    // 1. Format API login : données directes
    // 2. Format API get_by_id : données dans 'etudiant'
    final data = json['etudiant'] ?? json;

    // Construire le nom complet à partir de nom et prenom si disponible
    String? fullName = data['name'];
    if (fullName == null && data['nom'] != null && data['prenom'] != null) {
      fullName = '${data['nom']} ${data['prenom']}';
    }

    // Extraire les groupes TD
    List<String>? groupsTd;
    if (data['group_td'] is List) {
      groupsTd = (data['group_td'] as List)
          .map((g) => g['label']?.toString() ?? '')
          .where((label) => label.isNotEmpty)
          .toList();
    }

    // Gestion flexible du champ telephone (peut être dans mobile ou telephone)
    final telephoneValue = data['telephone'] ?? data['mobile'];

    return User(
      id: data['id'],
      name: fullName,
      email: data['email'],
      cin: data['cin'],
      idEtudiant: data['id_etudiant'] ?? data['id'],
      active: data['active'],
      anneeId: data['annee_id'],
      createdAt: data['created_at'],
      updatedAt: data['updated_at'],
      deletedAt: data['deleted_at'],
      apiToken: data['api_token'],
      niveauId: data['niveau_id'] ?? data['niveau']?['value'],
      cycleId: data['cycle_id'] ?? data['cycle']?['value'],
      mobile: data['mobile']?.toString() ?? telephoneValue?.toString(),
      birthDate: data['birth_date'] != null
          ? DateTime.tryParse(data['birth_date'])
          : (data['dateNaissance'] != null ? DateTime.tryParse(data['dateNaissance']) : null),
      gender: data['gender'] ?? data['sexe'],
      religion: data['religion'],
      imageUrl: data['image_url'] ?? data['photo'],
      type: data['type'] != null ? UserType.from(data['type']) : null,
      // Nouveaux champs backend - utilisation de ?? pour fallback
      nom: data['nom'] ?? data['name'],
      nomAr: data['nom_ar'],
      prenom: data['prenom'],
      prenomAr: data['prenom_ar'],
      numeroInscription: data['numero_inscription'],
      lieuNaissance: data['lieuNaissance'] ?? data['lieu_naissance'],
      telephone: telephoneValue?.toString(),
      photo: data['photo'] ?? data['image_url'],
      cycleLabel: data['cycle']?['label'] ?? data['cycleLabel'],
      niveauLabel: data['niveau']?['label'] ?? data['niveauLabel'],
      specialiteLabel: data['specialite']?['label'] ?? data['specialiteLabel'],
      groupsTd: groupsTd,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'cin': cin,
      'id_etudiant': idEtudiant,
      'active': active,
      'annee_id': anneeId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'deleted_at': deletedAt,
      'api_token': apiToken,
      'niveau_id': niveauId,
      'cycle_id': cycleId,
      'mobile': mobile,
      'birth_date': birthDate?.toIso8601String(),
      'gender': gender,
      'religion': religion,
      'image_url': imageUrl,
      'type': type?.value,
      // Nouveaux champs backend
      'nom': nom,
      'nom_ar': nomAr,
      'prenom': prenom,
      'prenom_ar': prenomAr,
      'numero_inscription': numeroInscription,
      'lieuNaissance': lieuNaissance,
      'telephone': telephone,
      'photo': photo,
      'cycle_label': cycleLabel,
      'niveau_label': niveauLabel,
      'specialite_label': specialiteLabel,
      'groups_td': groupsTd,
    };
  }
}

enum UserType {
  student,
  parent,
  employee;

  String get value => toString().split('.').last.toLowerCase();
  String get label => value[0].toUpperCase() + value.substring(1);

  static UserType? from(String value) {
    try {
      return UserType.values.firstWhere((e) => e.value == value.toLowerCase());
    } catch (_) {
      return null; // Return null if no match found
    }
  }
}
