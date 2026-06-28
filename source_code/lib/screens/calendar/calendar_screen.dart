import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/services/emploi_du_temps_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:my_school/utils/alert.dart';
import 'package:pdfx/pdfx.dart';

/// Écran pour afficher l'emploi du temps avec les deux semestres
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final EmploiDuTempsService _service = EmploiDuTempsService();

  PdfController? _semestre1Controller;
  PdfController? _semestre2Controller;

  bool _isLoadingSemestre1 = false;
  bool _isLoadingSemestre2 = false;

  bool _isDownloadingSemestre1 = false;
  bool _isDownloadingSemestre2 = false;

  @override
  void initState() {
    super.initState();
    _loadBothSemestres();
  }

  @override
  void dispose() {
    _semestre1Controller?.dispose();
    _semestre2Controller?.dispose();
    super.dispose();
  }

  Future<void> _loadBothSemestres() async {
    _loadSemestre1();
    _loadSemestre2();
  }

  Future<void> _loadSemestre1() async {
    setState(() => _isLoadingSemestre1 = true);
    try {
      final bytes = await _service.getEmploiDuTempsBySemestre(semestreId: 1);
      if (bytes != null && mounted) {
        setState(() {
          _semestre1Controller = PdfController(
            document: PdfDocument.openData(bytes),
          );
          _isLoadingSemestre1 = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingSemestre1 = false);
      }
    } catch (e) {
      print('❌ Erreur chargement semestre 1: $e');
      if (mounted) {
        setState(() => _isLoadingSemestre1 = false);
      }
    }
  }

  Future<void> _loadSemestre2() async {
    setState(() => _isLoadingSemestre2 = true);
    try {
      final bytes = await _service.getEmploiDuTempsBySemestre(semestreId: 2);
      if (bytes != null && mounted) {
        setState(() {
          _semestre2Controller = PdfController(
            document: PdfDocument.openData(bytes),
          );
          _isLoadingSemestre2 = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingSemestre2 = false);
      }
    } catch (e) {
      print('❌ Erreur chargement semestre 2: $e');
      if (mounted) {
        setState(() => _isLoadingSemestre2 = false);
      }
    }
  }

  Future<void> _downloadPDF(int semestreId) async {
    try {
      if (semestreId == 1) {
        setState(() => _isDownloadingSemestre1 = true);
      } else {
        setState(() => _isDownloadingSemestre2 = true);
      }

      final bytes = await _service.getEmploiDuTempsBySemestre(semestreId: semestreId);

      if (bytes == null) {
        Alert.error('Erreur', 'Impossible de télécharger le fichier');
        return;
      }

      // Obtenir le dossier de téléchargement
      Directory? directory;
      if (Platform.isAndroid) {
        // Essayer d'utiliser le dossier Downloads public
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          // Sinon utiliser le dossier de l'app
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        Alert.error('Erreur', 'Impossible d\'accéder au stockage');
        return;
      }

      final fileName = 'emploi_du_temps_semestre_$semestreId.pdf';
      final filePath = '${directory.path}/$fileName';

      print('💾 Enregistrement du fichier: $filePath');

      final file = File(filePath);
      await file.writeAsBytes(bytes);

      print('✅ Fichier enregistré avec succès: $filePath');

      // Message plus clair pour l'utilisateur
      String locationMessage;
      if (Platform.isAndroid && directory.path.contains('Download')) {
        locationMessage = 'Le fichier est dans:\nTéléchargements/$fileName\n\n(Ouvrez l\'application "Fichiers" ou "Mes fichiers")';
      } else {
        locationMessage = 'Le fichier est enregistré:\n$filePath';
      }

      Alert.success('Téléchargement réussi', locationMessage);

    } catch (e) {
      print('❌ Erreur téléchargement: $e');
      Alert.error('Erreur', 'Échec du téléchargement: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingSemestre1 = false;
          _isDownloadingSemestre2 = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Emploi du temps',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.secondary),
      ),
      body: RefreshIndicator(
        onRefresh: _loadBothSemestres,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: REdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Semestre 1
              _buildSemestreSection(
                title: 'Semestre 1',
                pdfController: _semestre1Controller,
                isLoading: _isLoadingSemestre1,
                isDownloading: _isDownloadingSemestre1,
                onDownload: () => _downloadPDF(1),
                onRefresh: _loadSemestre1,
                color: Color(0xFF4CAF50),
              ),

              SizedBox(height: 24.h),

              // Semestre 2
              _buildSemestreSection(
                title: 'Semestre 2',
                pdfController: _semestre2Controller,
                isLoading: _isLoadingSemestre2,
                isDownloading: _isDownloadingSemestre2,
                onDownload: () => _downloadPDF(2),
                onRefresh: _loadSemestre2,
                color: Color(0xFF4CAF50),
              ),

              SizedBox(height: 40.h),

              // Image Edura en bas
              Center(
                child: Opacity(
                  opacity: 0.3,
                  child: Image.asset(
                    'assets/images/Plan de travail 11.png',
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSemestreSection({
    required String title,
    required PdfController? pdfController,
    required bool isLoading,
    required bool isDownloading,
    required VoidCallback onDownload,
    required VoidCallback onRefresh,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bouton du semestre
        Container(
          padding: REdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),

        SizedBox(height: 12.h),

        // PDF de l'emploi du temps
        if (isLoading)
          Container(
            height: 300.h,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: color),
                  SizedBox(height: 12.h),
                  Text(
                    'Chargement...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
                  ),
                ],
              ),
            ),
          )
        else if (pdfController != null)
          Container(
            height: 400.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: PdfView(
                controller: pdfController,
                scrollDirection: Axis.vertical,
                backgroundDecoration: BoxDecoration(
                  color: Colors.white,
                ),
                onDocumentError: (error) {
                  print('❌ Erreur PDF: $error');
                },
              ),
            ),
          )
        else
          Container(
            height: 200.h,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 48.sp, color: Colors.grey),
                  SizedBox(height: 8.h),
                  Text(
                    'Emploi du temps non disponible',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14.sp),
                  ),
                  SizedBox(height: 12.h),
                  TextButton.icon(
                    onPressed: onRefresh,
                    icon: Icon(Icons.refresh, size: 18.sp),
                    label: Text('Réessayer'),
                    style: TextButton.styleFrom(foregroundColor: color),
                  ),
                ],
              ),
            ),
          ),

        SizedBox(height: 12.h),

        // Bouton télécharger PDF
        if (pdfController != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isDownloading ? null : onDownload,
              icon: isDownloading
                  ? SizedBox(
                      width: 18.w,
                      height: 18.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.download, size: 20.sp),
              label: Text(
                isDownloading ? 'Téléchargement...' : 'Télécharger en PDF',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: REdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

