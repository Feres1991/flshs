import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/controllers/resultats_controller.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:pdfx/pdfx.dart';

class ResultatsScreen extends StatelessWidget {
  final int? semestreId;
  final int? sessionId;
  final String title;

  const ResultatsScreen({
    super.key,
    this.semestreId,
    this.sessionId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Créer un tag unique pour chaque combinaison de semestre/session
    String tagName;
    if (sessionId == 2) {
      // Contrôle
      tagName = 'resultats_controle';
    } else {
      // Principale
      tagName = 'resultats_${semestreId}_${sessionId ?? 1}';
    }

    // Créer le contrôleur avec le bon tag
    final controller = Get.put(
      ResultatsController(semestreId: semestreId, sessionId: sessionId),
      tag: tagName,
    );

    return AppScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF4A90E2),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset('assets/images/facSfax.png', height: 40),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF4A90E2)),
            onPressed: () => controller.loadResultats(),
          ),
        ],
      ),
      child: Obx(() {
        // Chargement
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Color(0xFF4A90E2)),
                SizedBox(height: 16),
                Text('Chargement des résultats...'),
              ],
            ),
          );
        }

        // Aucun résultat / file does not exist
        if (controller.pdfBytes.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assessment_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  controller.infoMessage.value.isNotEmpty
                      ? controller.infoMessage.value
                      : 'Aucun résultat disponible',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => controller.loadResultats(),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text('Réessayer', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          );
        }

        // Affichage du PDF
        final pdfController = PdfController(
          document: PdfDocument.openData(controller.pdfBytes.value!),
        );

        return PdfView(
          controller: pdfController,
          scrollDirection: Axis.vertical,
          backgroundDecoration: const BoxDecoration(color: Colors.white),
          onDocumentError: (error) {
            print('❌ Erreur PDF: $error');
          },
        );
      }),
    );
  }
}
