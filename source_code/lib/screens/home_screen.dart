import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/auth_controllers.dart';
import 'package:my_school/controllers/bottom_nav_controller.dart';
import 'package:my_school/features/examination/examination_controller.dart';
import 'package:my_school/screens/demandes/demandes_list_screen.dart';
import 'package:my_school/screens/resultats/resultats_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/utils/alert.dart';

import 'emploi_du_temps/emploi_du_temps_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final userName = authController.user?.name ?? 'Étudiant';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec logos
              Container(
                padding: REdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo et texte FLSHS à gauche
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FLSHS - Faculté des Lettres',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'et des Sciences Humaines de Sfax',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Logo FLSHS à droite
                    Image.asset(
                      'assets/images/facSfax.png',
                      height: 50.h,
                      width: 50.w,
                    ),
                  ],
                ),
              ),

              // Logo Edura et baseline
              Container(
                padding: REdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.white,
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/Plan de travail 11.png',
                      height: 35.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'La puissance du digital au service de l\'université',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 8.h),

              // Message de bienvenue avec image
              Container(
                margin: REdgeInsets.symmetric(horizontal: 16),
                padding: REdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF2196F3).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour $userName,',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Bienvenue sur Edura',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Ici, votre organisation universitaire dans un seul espace.',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    // Image de l'étudiant
                    Container(
                      width: 100.w,
                      height: 100.h,
                      child: Image.asset(
                        'assets/images/Plan de travail 14.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              // Section Emploi du temps
              _buildSection(
                title: 'Emploi du temps',
                color: Colors.amber,
                items: [
                  _SectionItem(
                    title: 'Semestre 1',
                    icon: Icons.calendar_month,
                    onTap: () => Get.to(() => EmploiDuTempsScreen(
                      semestreId: 1,
                      semestreLabel: 'Semestre 1',
                    )),
                  ),
                  _SectionItem(
                    title: 'Semestre 2',
                    icon: Icons.calendar_month,
                    onTap: () => Get.to(() => EmploiDuTempsScreen(
                      semestreId: 2,
                      semestreLabel: 'Semestre 2',
                    )),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Section Calendrier examen
              _buildSection(
                title: 'Calendrier examen',
                color: Color(0xFF9C27B0),
                items: [
                  _SectionItem(
                    title: 'Principale\nSemestre 1',
                    icon: Icons.calendar_today,
                    onTap: () async {
                      // Créer ou récupérer le contrôleur et recharger avec les nouveaux paramètres
                      final tag = 'exam_main';
                      ExaminationController controller;

                      if (Get.isRegistered<ExaminationController>(tag: tag)) {
                        controller = Get.find<ExaminationController>(tag: tag);
                        await controller.reload(1, 1);
                      } else {
                        controller = Get.put(
                          ExaminationController()..setSemestreAndSession(1, 1),
                          tag: tag,
                        );
                      }

                      Get.find<BottomNavController>().changePage(3);
                    },
                  ),
                  _SectionItem(
                    title: 'Principale\nSemestre2',
                    icon: Icons.calendar_today,
                    onTap: () async {
                      // Créer ou récupérer le contrôleur et recharger avec les nouveaux paramètres
                      final tag = 'exam_main';
                      ExaminationController controller;

                      if (Get.isRegistered<ExaminationController>(tag: tag)) {
                        controller = Get.find<ExaminationController>(tag: tag);
                        await controller.reload(2, 1);
                      } else {
                        controller = Get.put(
                          ExaminationController()..setSemestreAndSession(2, 1),
                          tag: tag,
                        );
                      }

                      Get.find<BottomNavController>().changePage(3);
                    },
                  ),
                  _SectionItem(
                    title: 'Contrôle',
                    icon: Icons.calendar_today,
                    onTap: () async {
                      print('🎯 Clique sur Contrôle - Calendrier examen');
                      // Créer ou récupérer le contrôleur et recharger avec les nouveaux paramètres
                      final tag = 'exam_main';
                      ExaminationController controller;

                      if (Get.isRegistered<ExaminationController>(tag: tag)) {
                        print('✅ Contrôleur trouvé avec le tag: $tag');
                        controller = Get.find<ExaminationController>(tag: tag);
                        print('📤 Appel de reload avec (semestre: null, session: 2)');
                        await controller.reload(null, 2);
                      } else {
                        print('❌ Contrôleur non trouvé, création...');
                        controller = Get.put(
                          ExaminationController()..setSemestreAndSession(null, 2),
                          tag: tag,
                        );
                      }

                      print('🔄 Changement de page vers l\'écran d\'examen (page 3)');
                      Get.find<BottomNavController>().changePage(3);
                    },
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Section Résultat
              _buildSection(
                title: 'Résultat',
                color: Color(0xFF2196F3),
                items: [
                  _SectionItem(
                    title: 'Principale\nSemestre 1',
                    icon: Icons.assessment,
                    onTap: () => Get.to(() => ResultatsScreen(
                      semestreId: 1,
                      sessionId: 1,
                      title: 'Résultats Semestre 1',
                    )),
                  ),
                  _SectionItem(
                    title: 'Principale\nSemestre 2',
                    icon: Icons.assessment,
                    onTap: () => Get.to(() => ResultatsScreen(
                      semestreId: 2,
                      sessionId: 1,
                      title: 'Résultats Semestre 2',
                    )),
                  ),
                  _SectionItem(
                    title: 'Contrôle',
                    icon: Icons.assessment,
                    onTap: () => Get.to(() => ResultatsScreen(
                      semestreId: null,
                      sessionId: 2,
                      title: 'Résultats Contrôle',
                    )),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Section Demandes
              _buildSection(
                title: 'Demandes',
                color: Color(0xFF00897B),
                items: [
                  _SectionItem(
                    title: 'Attestation\nde présence',
                    icon: Icons.description,
                    onTap: () => Get.to(() => const DemandesListScreen()),
                  ),
                ],
              ),

              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Color color,
    required List<_SectionItem> items,
  }) {
    return Padding(
      padding: REdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: items.map((item) {
              return Expanded(
                child: Padding(
                  padding: REdgeInsets.only(
                    right: items.indexOf(item) < items.length - 1 ? 12 : 0,
                  ),
                  child: _buildSectionCard(
                    title: item.title,
                    icon: item.icon,
                    color: color,
                    onTap: item.onTap,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: REdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: REdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 28.sp,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionItem {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  _SectionItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

