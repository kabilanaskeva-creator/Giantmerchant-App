import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../models/customer_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';

/// Ant Design Add Customer form matching the Giant Merchants layout:
/// `* Shop / Customer name`, `* Mobile (+91)`, `* Beat / Area`,
/// `* GST Treatment`, `Address`, `Pin code`, and `Customer Tier`.
class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({
    super.key,
    this.initialBeat,
  });

  final String? initialBeat;

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  static const List<String> _gstTreatments = [
    'Unregistered Business',
    'Registered Business - Regular',
    'Registered Business - Composition',
    'Consumer',
  ];

  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _gstinController = TextEditingController();
  final _addressController = TextEditingController();
  final _pinCodeController = TextEditingController();

  late String _selectedBeat;
  String _selectedGstTreatment = _gstTreatments.first;
  CustomerTier _selectedTier = CustomerTier.tier1;

  @override
  void initState() {
    super.initState();
    _selectedBeat = widget.initialBeat ?? 'TARAMANI -1';
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _mobileController.dispose();
    _gstinController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  bool get _requiresGstin => _selectedGstTreatment.startsWith('Registered');

  void _saveCustomer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final rawMobile = _mobileController.text.trim();
    final formattedPhone =
        rawMobile.startsWith('+91') ? rawMobile : '+91 $rawMobile';

    final service = SalesScope.of(context);
    final created = service.addCustomer(
      shopName: _shopNameController.text,
      phone: formattedPhone,
      beat: _selectedBeat,
      gstTreatment: _selectedGstTreatment,
      gstin: _requiresGstin ? _gstinController.text : '',
      address: _addressController.text,
      pinCode: _pinCodeController.text,
      tier: _selectedTier,
    );

    AppFeedback.showMessage(
      context,
      '${created.shopName} added to Customers.',
      isSuccess: true,
    );
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final beats = SalesScope.of(context).beats;
    if (!beats.contains(_selectedBeat) && beats.isNotEmpty) {
      _selectedBeat = beats.first;
    }

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'Add Customer',
        showLogo: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel(text: 'Shop / Customer name', isRequired: true),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('add_customer_shop_input'),
                controller: _shopNameController,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter shop or customer name'
                    : null,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const _FieldLabel(text: 'Mobile', isRequired: true),
              const SizedBox(height: 8),
              _MobileAddonField(
                key: const Key('add_customer_mobile_input'),
                controller: _mobileController,
              ),
              const SizedBox(height: 18),
              const _FieldLabel(text: 'Beat / Area', isRequired: true),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedBeat),
                initialValue: _selectedBeat,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.colorTextQuaternary,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
                items: beats
                    .map(
                      (beat) => DropdownMenuItem<String>(
                        value: beat,
                        child: Text(
                          beat,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.colorText,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedBeat = value);
                },
              ),
              const SizedBox(height: 18),
              const _FieldLabel(text: 'GST Treatment', isRequired: true),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedGstTreatment),
                initialValue: _selectedGstTreatment,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.colorTextQuaternary,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
                items: _gstTreatments
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.colorText,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedGstTreatment = value);
                  }
                },
              ),
              if (_requiresGstin) ...[
                const SizedBox(height: 18),
                const _FieldLabel(text: 'GSTIN', isRequired: true),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('add_customer_gstin_input'),
                  controller: _gstinController,
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) {
                    if (!_requiresGstin) return null;
                    if (v == null || v.trim().length < 15) {
                      return 'Enter valid 15-character GSTIN';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    hintText: 'e.g. 33AABCS1429B1Z5',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const _FieldLabel(text: 'Address'),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('add_customer_address_input'),
                controller: _addressController,
                minLines: 3,
                maxLines: 4,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const _FieldLabel(text: 'Pin code'),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('add_customer_pincode_input'),
                controller: _pinCodeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  counterText: '',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const _FieldLabel(text: 'Customer Tier'),
              const SizedBox(height: 8),
              DropdownButtonFormField<CustomerTier>(
                key: ValueKey(_selectedTier),
                initialValue: _selectedTier,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.colorTextQuaternary,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                items: CustomerTier.values
                    .map(
                      (tier) => DropdownMenuItem<CustomerTier>(
                        value: tier,
                        child: Row(
                          children: [
                            AntTag(
                              label: tier.label,
                              tone: AntTag.toneForTier(tier),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              tier == CustomerTier.tier1
                                  ? 'Lowest wholesale pricing'
                                  : tier == CustomerTier.tier2
                                      ? 'Standard wholesale pricing'
                                      : 'Retail / regular pricing',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.colorTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedTier = value);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saveCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandGoldLight,
                    foregroundColor: AppColors.brandBlack,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Save Customer',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandBlack,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.text,
    this.isRequired = false,
  });

  final String text;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (isRequired)
          const Text(
            '* ',
            style: TextStyle(
              color: AppColors.colorError,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.colorTextHeading,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MobileAddonField extends StatelessWidget {
  const _MobileAddonField({
    super.key,
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (_) {
        final digits = controller.text.replaceAll(RegExp(r'\D'), '');
        if (digits.length < 10) {
          return 'Enter a valid 10-digit mobile number';
        }
        return null;
      },
      builder: (fieldState) {
        final hasError = fieldState.hasError;
        final borderColor =
            hasError ? AppColors.colorError : AppColors.colorBorder;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.colorBgContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F6F8),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(AppSpacing.radiusSm - 1),
                      ),
                      border: Border(
                        right: BorderSide(color: borderColor, width: 1),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '+91',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.colorTextBody,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      onChanged: (val) => fieldState.didChange(val),
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.colorText,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  fieldState.errorText!,
                  style: const TextStyle(
                    color: AppColors.colorError,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
