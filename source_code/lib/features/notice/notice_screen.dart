import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:my_school/features/notice/notice_controller.dart';
import 'package:my_school/features/notice/notice_model.dart';
import 'package:my_school/features/notice/notice_view_screen.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/circular_network_image.dart';
import 'package:my_school/widgets/no_data.dart';
import 'package:html/parser.dart' as html_parser;

class NoticeScreen extends StatelessWidget {
  const NoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NoticeController controller = Get.isRegistered<NoticeController>() ? Get.find<NoticeController>() : Get.put(NoticeController());

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text(AppText.notice, style: AppStyles.titleText),
      ),
      body: Obx(() {
        final notices = controller.notices;

        if (controller.isFetching && notices.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (notices.isEmpty) {
          return NoData(message: AppText.noDataFound.replaceAll(":data", AppText.notice));
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchNotices(refresh: true),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: ListView.separated(
              controller: controller.scrollController,
              itemCount: notices.length,
              separatorBuilder: (_, __) => Divider(color: AppColors.border, height: 24.h, indent: 72.w),
              itemBuilder: (context, index) {
                final item = notices[index];
                return _noticeCard(context, controller, item);
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _noticeCard(BuildContext context, NoticeController controller, NoticeModel item) {
    return InkWell(
      onTap: () => Get.to(() => NoticeViewScreen(notice: item)),
      borderRadius: BorderRadius.circular(8.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircularNetworkImage(item.image, size: 60.w),

          SizedBox(width: 12.w),

          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppStyles.titleText.copyWith(fontSize: 15.sp)),
                SizedBox(height: 4.h),
                Text(
                  _htmlToPlainText(item.description),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.smallText.copyWith(color: AppColors.secondary, height: 1.4),
                ),
                SizedBox(height: 6.h),
                Text(item.timeAge, style: AppStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _htmlToPlainText(String htmlString) {
    final document = html_parser.parse(htmlString);
    return document.body?.text.trim() ?? '';
  }
}
