import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/features/transport/models/assigned_vehicle_model.dart';
import 'package:my_school/features/transport/models/pickup_location_model.dart';
import 'package:my_school/features/transport/models/transport_path_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/image.dart';
import 'package:my_school/utils/strings.dart';

class VehicleDetailsCard extends StatelessWidget {
  final AssignedVehicleModel vehicle;
  final TransportPathModel? path;
  final PickupLocationModel? pickupLocation;

  const VehicleDetailsCard({super.key, required this.vehicle, this.path, this.pickupLocation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.box(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppText.assignedVehicle, style: AppStyles.titleText),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _vehicleImg(vehicle.imageUrl),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.model, style: AppStyles.titleText.copyWith(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text('${AppText.regNo}: ${vehicle.registrationNumber}', style: AppStyles.bodyText),
                    const SizedBox(height: 4),
                    Text('${AppText.capacity}: ${vehicle.capacity}', style: AppStyles.bodyText),
                  ],
                ),
              ),
            ],
          ),
          if (pickupLocation != null) ...[
            Text("${AppText.pickupPoint}: ${pickupLocation!.name}", style: AppStyles.bodyText),
            const SizedBox(height: 4),
            Text(pickupLocation!.address, style: AppStyles.smallText),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Text(AppText.driverInformation, style: AppStyles.titleText.copyWith(fontSize: 16)),
          const SizedBox(height: 8),
          _buildInfoRow(AppText.name, vehicle.driverName),
          _buildInfoRow(AppText.contact, vehicle.driverContact),
          _buildInfoRow(AppText.license, vehicle.driverLicense),
        ],
      ),
    );
  }

  Widget _vehicleImg(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Img.network(
        vehicle.imageUrl,
        width: 100.w,
        height: 100.h,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 100.w,
          height: 100.h,
          color: AppColors.grey.withAlpha(20),
          child: const Icon(Icons.directions_car, size: 40, color: AppColors.grey),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(width: 16),
          Expanded(child: Text(value, textAlign: TextAlign.end, style: AppStyles.bodyText)),
        ],
      ),
    );
  }
}
