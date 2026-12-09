import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../models/customer_model.dart';

/// Compact popup dialog showing the customer's saved map location / address
/// with `Cancel` and `Navigate to Map` actions.
class CustomerLocationSheet extends StatelessWidget {
  const CustomerLocationSheet({
    super.key,
    required this.customer,
  });

  final CustomerModel customer;

  static Future<void> show(
    BuildContext context, {
    required CustomerModel customer,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => CustomerLocationSheet(customer: customer),
    );
  }

  /// Resolves the Google Maps URI from the customer's saved map link/pin,
  /// falling back to a Google Maps search for their shop address.
  static Uri resolveGoogleMapsUri(CustomerModel customer) {
    final pin = customer.locationPin.trim();
    if (pin.isNotEmpty) {
      final parsed = Uri.tryParse(pin);
      if (parsed != null &&
          (parsed.scheme == 'http' || parsed.scheme == 'https')) {
        return parsed;
      }
      return Uri.https(
        'www.google.com',
        '/maps/search/',
        {'api': '1', 'query': pin},
      );
    }

    final parts = [
      customer.shopName,
      if (customer.address.isNotEmpty) customer.address,
      if (customer.city.isNotEmpty) customer.city,
      if (customer.state.isNotEmpty) customer.state,
      if (customer.pinCode.isNotEmpty) customer.pinCode,
    ];
    final query = parts.where((p) => p.trim().isNotEmpty).join(', ');
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': query.isNotEmpty ? query : customer.beat},
    );
  }

  String get _subtitle {
    final pin = customer.locationPin.trim();
    if (pin.isNotEmpty) return pin;
    final parts = [
      if (customer.address.isNotEmpty) customer.address,
      if (customer.city.isNotEmpty) customer.city,
      if (customer.state.isNotEmpty) customer.state,
      if (customer.pinCode.isNotEmpty) customer.pinCode,
    ];
    return parts.isNotEmpty ? parts.join(', ') : customer.beat;
  }

  Future<void> _navigateToMap(BuildContext context) async {
    final uri = resolveGoogleMapsUri(customer);
    Navigator.of(context).pop();
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      AppFeedback.showMessage(
        context,
        'Could not open Google Maps.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.brandGold,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: AppColors.brandDarkForestGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorTextHeading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('location_cancel_btn'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorTextHeading,
                        side: const BorderSide(color: AppColors.colorBorder),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const Key('location_navigate_map_btn'),
                      onPressed: () => _navigateToMap(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandForestGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      icon: const Icon(Icons.directions_outlined, size: 17),
                      label: const Text(
                        'Navigate to Map',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
