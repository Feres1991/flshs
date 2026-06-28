import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/services/api_service.dart';
import 'package:my_school/utils/end_points.dart';
import 'package:my_school/utils/alert.dart';
import 'package:my_school/widgets/app_scaffold.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthController authController = Get.find<AuthController>();

  // Controllers pour les champs de texte
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController dateNaissanceController = TextEditingController();
  final TextEditingController cinController = TextEditingController();
  final TextEditingController lieuNaissanceController = TextEditingController();
  final TextEditingController telephoneController = TextEditingController();
  final TextEditingController rueController = TextEditingController();
  final TextEditingController codePostalController = TextEditingController();
  final TextEditingController gouvernoratController = TextEditingController();
  final TextEditingController anneeBacController = TextEditingController();
  final TextEditingController sectionController = TextEditingController();
  final TextEditingController mentionController = TextEditingController();
  final TextEditingController sessionController = TextEditingController();
  final TextEditingController cycleController = TextEditingController();
  final TextEditingController niveauController = TextEditingController();
  final TextEditingController specialiteController = TextEditingController();
  final TextEditingController groupeController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // Variables pour les sélections
  String? selectedGender;
  String? selectedEtatCivil;
  String? selectedEtatEtudiant;
  String? selectedTypeInscription;
  File? selectedPhoto;
  DateTime? selectedDate;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = authController.user;
    print("========== LOADUSERDATA DEBUG ==========");
    print("User object: ${user.toString()}");
    print("user.name: ${user?.name}");
    print("user.nom: ${user?.nom}");
    print("user.prenom: ${user?.prenom}");
    print("user.telephone: ${user?.telephone}");
    print("user.mobile: ${user?.mobile}");
    print("========== END DEBUG ==========");

    if (user != null) {
      // Extraire nom et prenom du champ 'name' s'ils ne sont pas disponibles
      String nom = user.nom ?? '';
      String prenom = user.prenom ?? '';

      // Si nom ou prenom sont vides, essayer de les extraire du name complet
      if ((nom.isEmpty || prenom.isEmpty) && user.name != null && user.name!.isNotEmpty) {
        final parts = user.name!.trim().split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          nom = parts.first;
          prenom = parts.sublist(1).join(' ');
        } else if (parts.length == 1 && nom.isEmpty) {
          nom = parts.first;
        }
      }

      print("Extracted - nom: $nom, prenom: $prenom");

      nomController.text = nom;
      prenomController.text = prenom;
      cinController.text = user.cin ?? '';
      telephoneController.text = user.telephone ?? user.mobile ?? '';
      emailController.text = user.email ?? '';
      lieuNaissanceController.text = user.lieuNaissance ?? '';
      cycleController.text = user.cycleLabel ?? '';
      niveauController.text = user.niveauLabel ?? '';
      specialiteController.text = user.specialiteLabel ?? '';
      if (user.groupsTd != null && user.groupsTd!.isNotEmpty) {
        groupeController.text = user.groupsTd!.first;
      }
      if (user.birthDate != null) {
        selectedDate = user.birthDate;
        dateNaissanceController.text =
            '${user.birthDate!.day.toString().padLeft(2, '0')}/${user.birthDate!.month.toString().padLeft(2, '0')}/${user.birthDate!.year}';
      }
      selectedGender = user.gender;
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedPhoto = File(image.path);
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        dateNaissanceController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Préparer les données à envoyer
      final data = {
        'nom': nomController.text,
        'prenom': prenomController.text,
        'cin': cinController.text,
        'telephone': telephoneController.text,
        'email': emailController.text,
        'lieuNaissance': lieuNaissanceController.text,
        'dateNaissance': selectedDate?.toIso8601String(),
        'sexe': selectedGender,
        'rue': rueController.text,
        'codePostal': codePostalController.text,
        'gouvernorat': gouvernoratController.text,
        'anneeBac': anneeBacController.text,
        'section': sectionController.text,
        'mention': mentionController.text,
        'session': sessionController.text,
        'etatCivil': selectedEtatCivil,
        'etatEtudiant': selectedEtatEtudiant,
        'typeInscription': selectedTypeInscription,
      };

      // Appeler l'API pour mettre à jour le profil
      final response = await ApiService().request(
        EndPoints.profileUpdate,
        method: 'POST',
        body: data,
      );

      if (response.success) {
        Alert.success('Succès', 'Profil mis à jour avec succès');
        // Recharger les données utilisateur
        await authController.loadUser();
        Get.back();
      } else {
        Alert.error('Erreur', response.message ?? 'Échec de la mise à jour');
      }
    } catch (e) {
      Alert.error('Erreur', 'Une erreur est survenue: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Text(
              'Compléter mon profil',
              style: TextStyle(
                color: Color(0xFF4A90E2),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Image.asset(
              'assets/images/facSfax.png',
              height: 50,
            ),
          ],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Educa.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Section: Informations générales
              _buildSectionTitle('Informations générales :'),
              const SizedBox(height: 16),

              _buildTextField('Nom :', nomController, required: true),
              _buildTextField('Prénom :', prenomController, required: true),
              _buildDateField('Date de naissance :', dateNaissanceController),
              _buildTextField('CIN :', cinController),

              // Section: Sexe
              _buildLabel('Sexe :'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Masculin'),
                      value: 'Masculin',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Féminin'),
                      value: 'Féminin',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Section: État Civil
              _buildLabel('État Civil :'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Célibataire'),
                      value: 'Célibataire',
                      groupValue: selectedEtatCivil,
                      onChanged: (value) {
                        setState(() {
                          selectedEtatCivil = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Marié(e)'),
                      value: 'Marié(e)',
                      groupValue: selectedEtatCivil,
                      onChanged: (value) {
                        setState(() {
                          selectedEtatCivil = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Divorcé(e)'),
                      value: 'Divorcé(e)',
                      groupValue: selectedEtatCivil,
                      onChanged: (value) {
                        setState(() {
                          selectedEtatCivil = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildTextField('Nationalité :', TextEditingController()),
              _buildTextField('Lieu de Naissance :', lieuNaissanceController),
              _buildTextField('Téléphone :', telephoneController),

              // Photo
              _buildLabel('Photo :'),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      if (selectedPhoto != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            selectedPhoto!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        const Icon(Icons.camera_alt, color: Colors.grey),
                      const SizedBox(width: 12),
                      Text(
                        selectedPhoto != null ? 'Photo sélectionnée' : 'Choisir ou fichier',
                        style: TextStyle(color: Colors.grey[600], letterSpacing: 0.2),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Section: Adresse
              _buildSectionTitle('Adresse :'),
              const SizedBox(height: 16),
              _buildTextField('Rue :', rueController),
              _buildTextField('Code Postale :', codePostalController),
              _buildTextField('Gouvernorat :', gouvernoratController),

              // Section: Baccalauréat
              _buildSectionTitle('Baccalauréat :'),
              const SizedBox(height: 16),
              _buildTextField('Année du bac :', anneeBacController),
              _buildTextField('Section:', sectionController),
              _buildTextField('Mention :', mentionController),
              _buildTextField('Session :', sessionController),

              // Section: Diplôme
              _buildSectionTitle('Diplôme :'),
              const SizedBox(height: 16),
              _buildTextField('Cycle :', cycleController, readOnly: true),
              _buildTextField('Niveau :', niveauController, readOnly: true),
              _buildTextField('Spécialité :', specialiteController, readOnly: true),
              _buildTextField('Groupe :', groupeController, readOnly: true),

              // Section: État Étudiant
              _buildLabel('État Étudiant :'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Déférgataire'),
                      value: 'Déférgataire',
                      groupValue: selectedEtatEtudiant,
                      onChanged: (value) {
                        setState(() {
                          selectedEtatEtudiant = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Non déférgataire'),
                      value: 'Non déférgataire',
                      groupValue: selectedEtatEtudiant,
                      onChanged: (value) {
                        setState(() {
                          selectedEtatEtudiant = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Section: Mise à jour E-mail
              _buildSectionTitle('Mise à jour E-mail :'),
              const SizedBox(height: 16),
              _buildTextField('E-mail :', emailController),

              // Section: Type d'inscription
              _buildLabel('Type d\'inscription :'),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Normale'),
                      value: 'Normale',
                      groupValue: selectedTypeInscription,
                      onChanged: (value) {
                        setState(() {
                          selectedTypeInscription = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Parallèle'),
                      value: 'Parallèle',
                      groupValue: selectedTypeInscription,
                      onChanged: (value) {
                        setState(() {
                          selectedTypeInscription = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Bouton Enregistrer
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Enregistrer',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
        ),
      )
    );
  }


  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF4A90E2),
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF4A90E2),
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool required = false,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(label),
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            style: const TextStyle(
              fontSize: 14,
              letterSpacing: 0.2,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF4A90E2), width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: required
                ? (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ce champ est requis';
                    }
                    return null;
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(label),
          TextFormField(
            controller: controller,
            readOnly: true,
            onTap: _selectDate,
            style: const TextStyle(
              fontSize: 14,
              letterSpacing: 0.2,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF4A90E2), width: 1),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIcon: const Icon(Icons.calendar_today, size: 20, color: Color(0xFF4A90E2)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    dateNaissanceController.dispose();
    cinController.dispose();
    lieuNaissanceController.dispose();
    telephoneController.dispose();
    rueController.dispose();
    codePostalController.dispose();
    gouvernoratController.dispose();
    anneeBacController.dispose();
    sectionController.dispose();
    mentionController.dispose();
    sessionController.dispose();
    cycleController.dispose();
    niveauController.dispose();
    specialiteController.dispose();
    groupeController.dispose();
    emailController.dispose();
    super.dispose();
  }
}

