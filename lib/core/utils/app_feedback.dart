import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Ant Design style lightweight toast/message feedback helper.
class AppFeedback {
  AppFeedback._();

  static void showMessage(
    BuildContext context,
    String text, {
    bool isError = false,
    bool isSuccess = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    IconData icon = Icons.info_outline_rounded;
    Color iconColor = AppColors.brandGoldLight;
    if (isSuccess) {
      icon = Icons.check_circle_rounded;
      iconColor = AppColors.colorSuccess;
    } else if (isError) {
      icon = Icons.error_rounded;
      iconColor = AppColors.colorError;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
  }
}
