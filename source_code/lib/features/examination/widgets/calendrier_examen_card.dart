import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:my_school/features/examination/models/calendrier_examen_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';

class CalendrierExamenCard extends StatelessWidget {
  final JourExamen jourExamen;

  const CalendrierExamenCard(this.jourExamen, {super.key});

  @override
  Widget build(BuildContext context) {
    // Parser la date (format: "08/01/2026")
    DateTime? parsedDate;
    try {
      parsedDate = DateFormat('dd/MM/yyyy').parse(jourExamen.date);
    } catch (e) {
      print('❌ Erreur parsing date: ${jourExamen.date}');
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: AppStyles.box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec date
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Color(0xFFB8E6E1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8.r),
                topRight: Radius.circular(8.r),
              ),
            ),
            child: Row(
              children: [
                // Icône calendrier
                Container(
                  width: 50.w,
                  height: 50.h,
                  decoration: BoxDecoration(
                    color: Color(0xFF4DB8AC),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (parsedDate != null) ...[
                        Text(
                          DateFormat('MMM').format(parsedDate),
                          style: AppStyles.bodyText.copyWith(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                        ),
                        Text(
                          DateFormat('dd').format(parsedDate),
                          style: AppStyles.titleText.copyWith(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else
                        Text(
                          jourExamen.date.split('/')[0],
                          style: AppStyles.titleText.copyWith(
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                // Date et jour
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jourExamen.jour,
                        style: AppStyles.titleText.copyWith(fontSize: 16.sp),
                      ),

                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des examens du jour
          ...jourExamen.detail.map((detail) => _buildExamenDetail(detail)),
        ],
      ),
    );
  }

  Widget _buildExamenDetail(DetailExamen detail) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Matière
          Text(
            detail.matiere,
            style: AppStyles.titleText.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),

          // Horaire
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16.sp,
                color: Color(0xFF4DB8AC),
              ),
              SizedBox(width: 8.w),
              Text(
                detail.quart,
                style: AppStyles.bodyText.copyWith(
                  color: Color(0xFF4DB8AC),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          // Salle
          Row(
            children: [
              Icon(
                Icons.meeting_room,
                size: 16.sp,
                color: AppColors.danger,
              ),
              SizedBox(width: 8.w),
              Text(
                detail.salle,
                style: AppStyles.bodyText.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

