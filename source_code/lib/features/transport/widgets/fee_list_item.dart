import 'package:flutter/material.dart';
import 'package:my_school/features/transport/models/conveyance_fee_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';

class FeeListItem extends StatelessWidget {
  final ConveyanceFeeModel fee;

  const FeeListItem({super.key, required this.fee});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.box(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fee.monthLabel, style: AppStyles.titleText.copyWith(fontSize: 16)),
              const SizedBox(height: 4),
              Text('Due Date: ${friendlyDate(DateTime.parse(fee.dueDate))}', style: AppStyles.bodyText.copyWith(color: AppColors.danger)),
            ],
          ),
          Text(
            '\$${fee.fee}', // fee is int, so no need for toStringAsFixed
            style: AppStyles.titleText.copyWith(color: AppColors.primary, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
