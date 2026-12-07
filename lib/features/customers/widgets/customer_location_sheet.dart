import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../models/customer_model.dart';
import '../../../services/sales_data_service.dart';
import '../../../shared/components/ant_tag.dart';

/// Modal bottom sheet displaying a customer's beat, full address, and
/// editable GPS/landmark pin with Copy Address and Save Location actions.
class CustomerLocationSheet extends StatefulWidget {
  const CustomerLocationSheet({
    super.key,
    required this.customer,
  });

  final CustomerModel customer;

  static Future<void> show(
    BuildContext context, {
    required CustomerModel customer,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.colorBgContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => CustomerLocationSheet(customer: customer),
    );
  }

  @override
  State<CustomerLocationSheet> createState() => _CustomerLocationSheetState();
}

class _CustomerLocationSheetState extends State<CustomerLocationSheet> {
  late final TextEditingController _pinController;

  @override
  void initState() {
    super.initState();
    _pinController = TextEditingController(text: widget.customer.locationPin);
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  String get _formattedAddress {
    final c = widget.customer;
    final parts = [
      if (c.address.isNotEmpty) c.address,
      if (c.city.isNotEmpty) c.city,
      if (c.state.isNotEmpty) c.state,
      if (c.pinCode.isNotEmpty) c.pinCode,
    ];
    return parts.isNotEmpty ? parts.join(', ') : c.beat;
  }

  void _copyAddress() {
    final text = [
      widget.customer.shopName,
      _formattedAddress,
      if (_pinController.text.trim().isNotEmpty) _pinController.text.trim(),
    ].join('\n');
    Clipboard.setData(ClipboardData(text: text));
    AppFeedback.showMessage(
      context,
      'Copied ${widget.customer.shopName} location.',
      isSuccess: true,
    );
  }

  void _saveLocationPin() {
    final service = SalesScope.of(context);
    service.updateCustomer(
      widget.customer.copyWith(locationPin: _pinController.text.trim()),
    );
    Navigator.of(context).pop();
    AppFeedback.showMessage(
      context,
      'Updated location for ${widget.customer.shopName}.',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.brandGold,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.location_on_outlined,
                    size: 21,
                    color: AppColors.brandDarkForestGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.customer.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            widget.customer.customerCode,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.colorTextSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AntTag(
                            label: widget.customer.beat,
                            tone: AntTagTone.gold,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.colorBgLayout,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.brandGoldBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SHOP ADDRESS',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.colorTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formattedAddress,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: AppColors.colorText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'GPS Coordinates / Landmark Pin',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.colorTextBody,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('customer_location_pin_input'),
              controller: _pinController,
              decoration: const InputDecoration(
                hintText: 'e.g. 12.9815° N, 80.2432° E or Near Main Bus Stop',
                prefixIcon: Icon(
                  Icons.pin_drop_outlined,
                  size: 18,
                  color: AppColors.brandForestGreen,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('copy_customer_location_btn'),
                    onPressed: _copyAddress,
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy Address'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandForestGreen,
                      side: const BorderSide(color: AppColors.brandGoldBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('save_customer_location_btn'),
                    onPressed: _saveLocationPin,
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Save Location'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandForestGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
