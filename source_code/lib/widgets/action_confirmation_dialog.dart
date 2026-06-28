import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_school/utils/strings.dart';

class ActionConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback onConfirm;
  final String? confirmText;
  final String? cancelText;

  const ActionConfirmationDialog({super.key, required this.title, required this.content, required this.onConfirm, this.confirmText, this.cancelText});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text(cancelText ?? AppText.cancel)),
        ElevatedButton(
          onPressed: () {
            Get.back(); // Close the dialog
            onConfirm(); // Execute the confirmation action
          },
          child: Text(confirmText ?? AppText.confirm),
        ),
      ],
    );
  }
}
