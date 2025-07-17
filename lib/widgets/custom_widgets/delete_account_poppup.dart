import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/utils/app_colors.dart';

class DeleteAccountDialog extends StatelessWidget {
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  final UserController _userController = Get.find();

  DeleteAccountDialog({
    Key? key,
    required this.onConfirm,
    required this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'deleteAccount'.tr,
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        'deleteConfirmation'.tr,
        style: TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: Text(
            'cancel'.tr,
            style: TextStyle(color: AppColors.greyColor),
          ),
        ),
        TextButton(
          onPressed: onConfirm,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.secondaryColor,
          ),
          child: Text('confirm'.tr),
        ),
      ],
    );
  }
}
