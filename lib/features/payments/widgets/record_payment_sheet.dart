import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../models/payment_model.dart';
import '../../../services/sales_data_service.dart';
import '../../../shared/components/ant_button.dart';
import '../../../shared/components/ant_input.dart';

/// Bottom sheet modal for recording a customer payment collection.
class RecordPaymentSheet extends StatefulWidget {
  const RecordPaymentSheet({
    super.key,
    this.initialCustomer,
    this.orderId,
  });

  final CustomerModel? initialCustomer;
  final String? orderId;

  static Future<void> show(
    BuildContext context, {
    CustomerModel? initialCustomer,
    String? orderId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.colorBgContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (_) => RecordPaymentSheet(
        initialCustomer: initialCustomer,
        orderId: orderId,
      ),
    );
  }

  @override
  State<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  CustomerModel? _selectedCustomer;
  PaymentMode _mode = PaymentMode.cash;

  @override
  void initState() {
    super.initState();
    _selectedCustomer = widget.initialCustomer;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final customers = SalesScope.of(context).customers;
    if (_selectedCustomer == null && customers.isNotEmpty) {
      _selectedCustomer = customers.first;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final customer = _selectedCustomer;
    if (customer == null) return;

    final amount = double.parse(_amountController.text.trim());
    final service = SalesScope.of(context);
    final receipt = service.recordPayment(
      customer: customer,
      amount: amount,
      mode: _mode,
      orderId: widget.orderId,
      reference: _referenceController.text,
    );

    Navigator.of(context).pop();
    AppFeedback.showMessage(
      context,
      '${AppFormatters.formatCurrency(receipt.amount)} collected (${receipt.receiptNumber}).',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final customers = service.customers;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.colorBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Record Payment Collection',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<CustomerModel>(
                key: ValueKey(_selectedCustomer?.id),
                initialValue: customers.contains(_selectedCustomer)
                    ? _selectedCustomer
                    : (customers.isNotEmpty ? customers.first : null),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Customer',
                  prefixIcon: Icon(Icons.storefront_outlined, size: 18),
                ),
                items: customers
                    .map(
                      (c) => DropdownMenuItem<CustomerModel>(
                        value: c,
                        child: Text(
                          c.shopName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedCustomer = val),
              ),
              const SizedBox(height: 14),
              AntInput(
                label: 'Amount (₹)',
                hintText: 'e.g. 2500',
                controller: _amountController,
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                isRequired: true,
                validator: (val) {
                  final parsed = double.tryParse((val ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Payment Mode',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextBody,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PaymentMode.values.map((mode) {
                  final selected = _mode == mode;
                  return ChoiceChip(
                    label: Text(mode.label),
                    selected: selected,
                    selectedColor: AppColors.brandGoldSurface,
                    backgroundColor: AppColors.colorBgLayout,
                    side: BorderSide(
                      color: selected
                          ? AppColors.brandGold
                          : AppColors.colorBorder,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppColors.brandForestGreen
                          : AppColors.colorTextSecondary,
                    ),
                    onSelected: (_) => setState(() => _mode = mode),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              AntInput(
                label: 'Reference / UTR (Optional)',
                hintText: 'UPI Ref or Cheque number',
                controller: _referenceController,
                prefixIcon: Icons.tag_rounded,
              ),
              const SizedBox(height: 18),
              AntButton(
                label: 'Confirm Collection',
                icon: Icons.check_circle_outline,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
