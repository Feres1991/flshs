import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/transport/transport_controller.dart';
import 'package:my_school/features/transport/widgets/fee_list_item.dart';
import 'package:my_school/features/transport/widgets/vehicle_details_card.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/no_data.dart';

class TransportScreen extends StatelessWidget {
  const TransportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TransportController controller = Get.put(TransportController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text(AppText.transport),
      ),
      body: Obx(() {
        if (controller.isLoading && controller.vehicle == null && controller.fees.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.vehicle == null && controller.fees.isEmpty) {
          return NoData(message: AppText.noDataFound.replaceAll(':data', AppText.transport));
        }

        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.vehicle != null)
                  VehicleDetailsCard(
                    vehicle: controller.vehicle!,
                    path: controller.path,
                    pickupLocation: controller.pickupLocation,
                  ),
                if (controller.vehicle != null && controller.fees.isNotEmpty) const SizedBox(height: 24),
                if (controller.fees.isNotEmpty) ...[
                  Text('Conveyance Fee History', style: AppStyles.titleText.copyWith(fontSize: 18)),
                  const SizedBox(height: 16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.fees.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final fee = controller.fees[index];
                      return FeeListItem(fee: fee);
                    },
                  ),
                ]
              ],
            ),
          ),
        );
      }),
    );
  }
}
