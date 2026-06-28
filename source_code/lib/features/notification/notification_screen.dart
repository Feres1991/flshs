import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/features/notification/notification_controller.dart';
import 'package:my_school/features/notification/notification_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_scaffold.dart';
import 'package:my_school/widgets/no_data.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController controller = Get.isRegistered<NotificationController>() ? Get.find<NotificationController>() : Get.put(NotificationController());

    return AppScaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(AppText.notifications),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.done_all), onPressed: controller.readAll),
        ],
      ),
      child: Obx(() {
        final notifications = controller.notifications;

        if (controller.isFetching && notifications.isEmpty) return const Center(child: CircularProgressIndicator());

        if (notifications.isEmpty) return NoData(message: AppText.noDataFound.replaceAll(":data", AppText.notifications));

        return RefreshIndicator(
          onRefresh: () => controller.fetchNotifications(refresh: true),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) => _notificationCard(context, controller, notifications[index]),
                ),
              ),

              if (controller.isFetching) const Center(child: CircularProgressIndicator(padding: EdgeInsets.all(8))) // show spinner
            ],
          ),
        );
      }),
    );
  }

  /// Card with swipe-to-delete and long-press actions
  Widget _notificationCard(BuildContext context, NotificationController controller, NotificationModel item) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.horizontal,
      background: _swipeBg(Alignment.centerRight),
      onDismissed: (_) async => await controller.deleteNotification(item.id),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          tileColor: item.read ? null : AppColors.primary.withAlpha(20),
          leading: _showIcon(item),
          title: Text(item.title, style: AppStyles.bodyText.copyWith(fontWeight: FontWeight.bold)),
          subtitle: _messageWithTime(item),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
          onTap: () => controller.markAsRead(item),
        ),
      ),
    );
  }

  Widget _showIcon(NotificationModel item) {
    return CircleAvatar(
      backgroundColor: item.meta!.color,
      radius: 24,
      child: Icon(Icons.notifications_none, color: Colors.white),
    );
  }

  Widget _messageWithTime(NotificationModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(item.message, style: AppStyles.smallText.copyWith(fontSize: 12.sp), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 6),
        Text(item.timeAgo, style: AppStyles.caption),
      ],
    );
  }

  Widget _swipeBg(Alignment alignment) {
    return Container(
      alignment: alignment,
      color: AppColors.danger.withAlpha(250),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
