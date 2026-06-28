import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/services/emploi_du_temps_service.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:pdfx/pdfx.dart';

/// Écran pour afficher l'emploi du temps d'un semestre
class EmploiDuTempsScreen extends StatefulWidget {
  final int semestreId;
  final String semestreLabel;

  const EmploiDuTempsScreen({
    super.key,
    required this.semestreId,
    required this.semestreLabel,
  });

  @override
  State<EmploiDuTempsScreen> createState() => _EmploiDuTempsScreenState();
}

class _EmploiDuTempsScreenState extends State<EmploiDuTempsScreen> {
  final EmploiDuTempsService _service = EmploiDuTempsService();
  PdfController? _pdfController;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEmploiDuTemps();
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  Future<void> _loadEmploiDuTemps() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('📅 Chargement emploi du temps pour semestre ${widget.semestreId}');
      final bytes = await _service.getEmploiDuTempsBySemestre(
        semestreId: widget.semestreId,
      );

      if (bytes != null && mounted) {
        setState(() {
          _pdfController = PdfController(
            document: PdfDocument.openData(bytes),
          );
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() {
          _errorMessage = 'Aucun emploi du temps disponible pour ce semestre';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Erreur chargement emploi du temps: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Erreur lors du chargement: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'Emploi du temps - ${widget.semestreLabel}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        iconTheme: IconThemeData(color: AppColors.secondary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEmploiDuTemps,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement de l\'emploi du temps...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: REdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64.sp, color: AppColors.danger),
              SizedBox(height: 16.h),
              Text(
                _errorMessage!,
                style: AppStyles.bodyText,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              ElevatedButton.icon(
                onPressed: _loadEmploiDuTemps,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: REdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_pdfController == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 64.sp, color: Colors.grey.shade400),
            SizedBox(height: 16.h),
            Text(
              'Aucun emploi du temps disponible',
              style: AppStyles.bodyText.copyWith(color: Colors.grey),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: _loadEmploiDuTemps,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualiser'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: REdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    // Afficher le PDF de l'emploi du temps
    return Container(
      color: Colors.white,
      child: PdfView(
        controller: _pdfController!,
        scrollDirection: Axis.vertical,
        backgroundDecoration: const BoxDecoration(
          color: Colors.white,
        ),
        onDocumentError: (error) {
          if (mounted) {
            setState(() {
              _errorMessage = 'Erreur PDF: $error';
              _pdfController = null;
            });
          }
        },
        onPageChanged: (page) {
          // Optionnel: afficher le numéro de page
        },
      ),
    );
  }
}

