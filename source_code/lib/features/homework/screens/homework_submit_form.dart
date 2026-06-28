import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:my_school/features/homework/homework_controller.dart';
import 'package:my_school/features/homework/models/homework_model.dart';
import 'package:my_school/theme/app_colors.dart';
import 'package:my_school/theme/app_styles.dart';
import 'package:my_school/utils/strings.dart';
import 'package:my_school/widgets/app_button.dart';

class HomeworkSubmitForm extends StatefulWidget {
  final HomeworkModel homework;

  const HomeworkSubmitForm({super.key, required this.homework});

  @override
  State<HomeworkSubmitForm> createState() => _HomeworkSubmitFormState();
}

class _HomeworkSubmitFormState extends State<HomeworkSubmitForm> {
  File? _pickedFile;
  String? _fileName;
  bool _isSubmitting = false;
  late TextEditingController _messageController;
  final _controller = Get.find<HomeworkController>();

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.homework.submission?.message ?? '');
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'jpg', 'jpeg', 'png']);

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile = File(result.files.single.path!);
        _fileName = result.files.single.name;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await _controller.submitHomework(widget.homework, message: _messageController.text.trim(), file: _pickedFile);
      if (mounted) Navigator.pop(context); // hide the form
    } catch (_) {
      // Error already handled in controller
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasExistingAttachment = widget.homework.submission?.attachment != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: AppStyles.box(color: AppColors.border),
            ),
          ),

          Center(child: Text(AppText.submitHomework, style: AppStyles.titleText)), // form title

          const SizedBox(height: 15),

          TextField(
            controller: _messageController,
            maxLines: 5,
            decoration: AppStyles.input(label: AppText.message, hint: AppText.enterHereHint.replaceAll(":field", AppText.message)),
          ),

          const SizedBox(height: 15),

          if (hasExistingAttachment && _pickedFile == null) _showExistingAttachment(),

          GestureDetector(onTap: _pickFile, child: _filePickingContainer()),

          const SizedBox(height: 25),

          InkWell(onTap: _submit, child: AppButton(AppText.submit, isLoading: _isSubmitting)),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _showExistingAttachment() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppStyles.box(color: AppColors.border.withAlpha(5)),
      child: Row(
        spacing: 10,
        children: [
          const Icon(Icons.insert_drive_file, size: 22, color: AppColors.primary),
          Expanded(
            child: Text(
              AppText.attachmentAlreadyExists,
              style: AppStyles.smallText.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          TextButton(
            onPressed: () => _controller.downloadAttachment(widget.homework.submission!.attachment!),
            child: Text(AppText.view, style: AppStyles.smallText.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _filePickingContainer() {
    return Container(
      height: 100,
      width: double.infinity,
      decoration: AppStyles.box(color: AppColors.primary.withAlpha(13)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.attach_file, size: 40, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(_fileName ?? AppText.attachFile, style: AppStyles.bodyText.copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}
