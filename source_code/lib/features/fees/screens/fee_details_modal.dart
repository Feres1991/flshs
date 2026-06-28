import 'package:flutter/material.dart';
import 'package:my_school/features/fees/models/fees_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/strings.dart';

class FeeDetailsModalContent extends StatelessWidget {
  final FeesModel fee;

  const FeeDetailsModalContent({super.key, required this.fee});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fee.feesType, style: AppStyles.titleText),
            const SizedBox(height: 12),
            _buildDetailRow(AppText.status, fee.status.label),
            _buildDetailRow(AppText.amount, fee.amount.toStringAsFixed(2)),
            _buildDetailRow(AppText.fine, fee.fineAmount.toStringAsFixed(2)),
            _buildDetailRow(AppText.paid, fee.paidAmount.toStringAsFixed(2)),
            _buildDetailRow(AppText.due, fee.dueAmount.toStringAsFixed(2)),
            _buildDetailRow(AppText.dueDate, friendlyDate(fee.dueDate)),
            const SizedBox(height: 10),
            if (fee.payments.isNotEmpty) ...[
              Text(AppText.payments, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              ...fee.payments.map((payment) => _buildPaymentItem(payment)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      spacing: 2,
      crossAxisAlignment: CrossAxisAlignment.start, // align top if multi-line
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
        Text(value, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildPaymentItem(Payment payment) {
    return Card(
      color: AppColors.bg,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          spacing: 2,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(AppText.date, friendlyDate(payment.date)),
            _buildDetailRow(AppText.method, payment.paymentMethod),
            _buildDetailRow(AppText.amount, payment.amount.toStringAsFixed(2)),
            if (payment.note != null && payment.note!.isNotEmpty) ...[
              Text(AppText.note, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
              Text(payment.note!, style: AppStyles.smallText),
            ],
          ],
        ),
      ),
    );
  }
}
