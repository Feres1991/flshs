import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/fees/fees_controller.dart';
import 'package:my_school/features/fees/models/fees_model.dart';
import 'package:my_school/features/fees/models/fees_status.dart';
import 'package:my_school/features/fees/screens/fee_details_modal.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/date_utils.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FeesController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Obx(() {
        // if (controller.isFetching && controller.fees.isEmpty) return const Center(child: CircularProgressIndicator());

        final fees = controller.filteredFees;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, controller),
            const SizedBox(height: 5),
            Expanded(
              child: fees.isEmpty && !controller.hasMore
                  ? NoData()
                  : RefreshIndicator(
                      onRefresh: controller.refreshFees,
                      child: _buildFeesList(fees, controller),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(BuildContext context, FeesController controller) {
    return AppBar(
      automaticallyImplyLeading: true,
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      title: Text(AppText.fees, style: AppStyles.bodyText),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: DropdownButtonHideUnderline(
            child: Obx(() => DropdownButton<FeesStatus?>(
                  value: controller.selectedStatus,
                  dropdownColor: Colors.white,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                  style: AppStyles.smallText.copyWith(color: AppColors.primary),
                  onChanged: controller.onStatusChanged,
                  items: [
                    DropdownMenuItem(value: null, child: Text(AppText.allStatus)),
                    ...FeesStatus.values.where((e) => e != FeesStatus.unknown).map((status) => DropdownMenuItem(value: status, child: Text(status.label))),
                  ],
                )),
          ),
        ),
      ],
    );
  }

  Widget _buildFeeCard(FeesModel fee, FeesController controller, BuildContext context) {
    return GestureDetector(
      onTap: () => _showFeeDetailsModal(context, fee),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppStyles.box(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(fee.feesType, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600))),
                AppLabel(fee.status.label, color: fee.status.color, rounded: true, light: true),
              ],
            ),
            const SizedBox(height: 6),
            Text('${AppText.amount}: ${fee.amount.toStringAsFixed(2)}', style: AppStyles.smallText),
            const SizedBox(height: 4),
            Text('${AppText.dueDate}: ${friendlyDate(fee.dueDate)}', style: AppStyles.font(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeesList(List<FeesModel> fees, FeesController controller) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: controller.scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: fees.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final fee = fees[index];
              return _buildFeeCard(fee, controller, context);
            },
          ),
        ),
        if (controller.isFetching) const Center(child: CircularProgressIndicator(padding: EdgeInsets.all(8))) // show spinner
      ],
    );
  }

  void _showFeeDetailsModal(BuildContext context, FeesModel fee) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: FeeDetailsModalContent(fee: fee),
      ),
    );
  }
}
