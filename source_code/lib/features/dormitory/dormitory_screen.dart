import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/features/dormitory/dormitory_controller.dart';
import 'package:my_school/features/dormitory/dormitory_room_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_label.dart';
import 'package:my_school/widgets/no_data.dart';

class DormitoryScreen extends StatelessWidget {
  const DormitoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DormitoryController controller = Get.isRegistered<DormitoryController>() ? Get.find<DormitoryController>() : Get.put(DormitoryController());

    return Scaffold(
      appBar: AppBar(title: Text(AppText.dormitory), forceMaterialTransparency: true),
      body: Obx(() {
        final dormitories = controller.dormitories;

        if (controller.isFetching && dormitories.isEmpty) return const Center(child: CircularProgressIndicator());

        if (dormitories.isEmpty) return NoData(message: AppText.noDataFound.replaceAll(":data", AppText.dormitory));

        return RefreshIndicator(
          onRefresh: () => controller.fetchDormitories(refresh: true),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: dormitories.length,
                  itemBuilder: (context, index) => _dormitoryCard(context, controller, dormitories[index]),
                ),
              ),
              if (controller.isFetching) const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())) // show spinner
            ],
          ),
        );
      }),
    );
  }

  Widget _dormitoryCard(BuildContext context, DormitoryController controller, DormitoryRoom item) {
    return Container(
      decoration: AppStyles.box(),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.dormitoryName, style: AppStyles.titleText.copyWith(fontSize: 18)),
                AppLabel(item.isAvailable ? AppText.available : AppText.booked, color: item.isAvailable ? AppColors.success : AppColors.danger, light: true),
              ],
            ),
            const SizedBox(height: 8),
            Text("${AppText.roomNo}: ${item.roomNumber}"),
            const SizedBox(height: 4),
            Row(children: [
              Text('${AppText.cost}:'),
              SizedBox(width: 4),
              Text(item.costPerBed.toStringAsFixed(2), style: AppStyles.font(color: AppColors.primary, weight: FontWeight.bold)),
            ]),
            const SizedBox(height: 4),
            Text("${AppText.noOfBed}: ${item.numberOfBed}"),
          ],
        ),
      ),
    );
  }
}
