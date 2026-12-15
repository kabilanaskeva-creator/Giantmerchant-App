import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/payment_proof_picker.dart';
import '../../../models/customer_model.dart';
import '../../../models/payment_model.dart';
import '../../../services/sales_data_service.dart';
import 'record_payment_form.dart';

/// Bottom sheet modal for recording a customer payment collection using the
/// unified ERP Record Payment form (Amount Received, Payment Date, Payment Mode,
/// Deposit To, Reference#, Payment proof, Notes, and Cancel / Save).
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
  final _notesController = TextEditingController();

  CustomerModel? _selectedCustomer;
  DateTime _paymentDate = DateTime.now();
  PaymentMode _mode = PaymentMode.cash;
  String _depositTo = 'CASH PAYMENT';
  String _proofName = '';
  bool _initializedAmount = false;
  bool _initializedDate = false;

  @override
  void initState() {
    super.initState();
    _selectedCustomer = widget.initialCustomer;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = SalesScope.of(context);
    if (!_initializedDate) {
      _initializedDate = true;
      _paymentDate = AppFormatters.dateOnly(service.now);
    }
    final customers = service.customers;
    if (_selectedCustomer == null && customers.isNotEmpty) {
      _selectedCustomer = customers.first;
    }
    if (!_initializedAmount && _selectedCustomer != null) {
      _initializedAmount = true;
      final due = service.invoiceOutstandingForCustomer(_selectedCustomer!.id);
      if (due > 0.01) {
        _amountController.text = due.toStringAsFixed(2);
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = AppFormatters.dateOnly(SalesScope.of(context).now);
    final initial = _paymentDate.isAfter(today) ? today : _paymentDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _paymentDate = picked);
    }
  }

  Future<void> _toggleMockProof() async {
    if (_proofName.isNotEmpty) {
      setState(() => _proofName = '');
      return;
    }
    final slug = (_selectedCustomer?.shopName ?? 'payment')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    try {
      final picked = await PaymentProofPicker.pickImageName(
        fallbackName: 'proof_$slug.jpg',
      );
      if (picked != null && picked.isNotEmpty && mounted) {
        setState(() => _proofName = picked);
      }
    } on PlatformException catch (e) {
      if (mounted) {
        AppFeedback.showMessage(
          context,
          e.message ?? 'Permission denied to pick payment proof image.',
          isError: true,
        );
      }
    }
  }

  void _onCustomerChanged(CustomerModel? val, SalesDataService service) {
    if (val == null) return;
    setState(() {
      _selectedCustomer = val;
      final due = service.invoiceOutstandingForCustomer(val.id);
      _amountController.text = due > 0.01 ? due.toStringAsFixed(2) : '';
    });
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
      depositTo: _depositTo,
      proofName: _proofName,
      notes: _notesController.text,
      collectedAt: _paymentDate,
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
    final activeCustomer = customers.contains(_selectedCustomer)
        ? _selectedCustomer
        : (customers.isNotEmpty ? customers.first : null);
    final outstandingBalance = activeCustomer != null
        ? service.invoiceOutstandingForCustomer(activeCustomer.id)
        : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Record Payment Collection',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Close',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.colorTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              RecordPaymentForm(
                formKey: _formKey,
                amountController: _amountController,
                referenceController: _referenceController,
                notesController: _notesController,
                outstandingBalance: outstandingBalance,
                enforceMaxOutstanding: false,
                paymentDate: _paymentDate,
                mode: _mode,
                depositTo: _depositTo,
                proofName: _proofName,
                onPickDate: _pickDate,
                onModeChanged: (val) => setState(() {
                  _mode = val;
                  _depositTo = RecordPaymentForm.defaultDepositForMode(val);
                }),
                onDepositChanged: (val) => setState(() => _depositTo = val),
                onToggleProof: _toggleMockProof,
                onCancel: () => Navigator.of(context).pop(),
                onSave: _submit,
                topField: DropdownButtonFormField<CustomerModel>(
                  key: ValueKey(activeCustomer?.id),
                  initialValue: activeCustomer,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Customer',
                    isDense: true,
                    prefixIcon: const Icon(Icons.storefront_outlined, size: 18),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide:
                          const BorderSide(color: AppColors.colorBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide:
                          const BorderSide(color: AppColors.colorBorder),
                    ),
                  ),
                  items: customers
                      .map(
                        (c) => DropdownMenuItem<CustomerModel>(
                          value: c,
                          child: Text(
                            c.shopName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => _onCustomerChanged(val, service),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
