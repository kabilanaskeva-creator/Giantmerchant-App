import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Picks a payment proof image filename on Android (requesting runtime media
/// permissions first) and falls back cleanly on desktop/web/test environments.
class PaymentProofPicker {
  static const MethodChannel channel =
      MethodChannel('giant_merchants/media_permission');

  static Future<String?> pickImageName({
    required String fallbackName,
  }) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final fileName =
            await channel.invokeMethod<String>('pickPaymentProofImage');
        if (fileName == null) {
          // Widget tests and hosts without a registered channel fall back cleanly.
          return fallbackName;
        }
        if (fileName.trim().isEmpty) {
          return null;
        }
        return fileName.trim();
      } on MissingPluginException {
        return fallbackName;
      }
    }
    return fallbackName;
  }
}
