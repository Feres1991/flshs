import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/examination/examination_controller.dart';
import 'package:my_school/features/examination/widgets/calendrier_examen_card.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';

class ExaminationScreen extends StatelessWidget {
  final int? semestreId;
  final int? sessionId;
  final String? title;

  const ExaminationScreen({
    super.key,
    this.semestreId,
    this.sessionId,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Utiliser un tag unifié pour tous les types d'examen
    const tagName = 'exam_main';

    print('📺 ========== BUILD EXAMINATION SCREEN ==========');
    print('   - semestreId (param): $semestreId');
    print('   - sessionId (param): $sessionId');
    print('   - title (param): $title');

    // Vérifier si le contrôleur existe déjà, sinon le créer
    ExaminationController controller;
    if (Get.isRegistered<ExaminationController>(tag: tagName)) {
      // Récupérer l'instance existante
      controller = Get.find<ExaminationController>(tag: tagName);
      print('   - ✅ Contrôleur trouvé avec tag: $tagName');
    } else {
      // Créer une nouvelle instance
      print('   - ❌ Contrôleur non trouvé, création avec tag: $tagName');
      controller = Get.put(
        ExaminationController()
          ..setSemestreAndSession(semestreId, sessionId),
        tag: tagName,
      );
    }

    print('   - isLoading: ${controller.isLoading}');
    print('   - calendrierExamen: ${controller.calendrierExamen}');
    print('📺 ========== FIN BUILD ==========');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title ?? AppText.examination,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/facSfax.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Educa.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Obx(() {
          // Trigger le rebuild quand les paramètres changent
          controller.refreshTrigger;

          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final calendrier = controller.calendrierExamen;

          // Vérifier si le calendrier est vide ou n'existe pas
          if (calendrier == null || calendrier.surveillance.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Calendrier d\'examen non disponible',
                      style: AppStyles.titleText.copyWith(
                        fontSize: 18,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun examen n\'est programmé pour le moment.',
                      style: AppStyles.bodyText.copyWith(
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => controller.fetchCalendrierExamen(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualiser'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête avec spécialité
                if (controller.specialite.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: AppStyles.box().copyWith(
                      color: Color(0xFFB8E6E1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spécialité',
                          style: AppStyles.bodyText.copyWith(
                              color: Color(0xFF0847D7),
                              fontWeight: FontWeight.bold
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.specialite,
                          style: AppStyles.titleText.copyWith(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Titre de la section
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Calendrier des examens',
                    style: AppStyles.titleText,
                  ),
                ),

                // Liste des jours d'examen
                ...calendrier.surveillance.map((jour) => CalendrierExamenCard(jour)),
              ],
            ),
          );
        }),
      ),
    );
  }
}
