import 'package:flutter/material.dart';
import 'package:my_school/utils/strings.dart';

class NoData extends StatelessWidget {
  final String message;
  final IconData icon;

  NoData({
    super.key,
    String? message,
    this.icon = Icons.info_outline,
  }) : message = message ?? AppText.noDataAvailable.replaceAll(':data', AppText.data);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
