import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../models/customer_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';

/// Mutable controller bundle for a single inline Contact Person row.
class _ContactPersonDraft {
  _ContactPersonDraft({
    this.salutation = 'Mr.',
    String firstName = '',
    String lastName = '',
    String email = '',
    String workPhone = '',
    String mobile = '',
  })  : firstNameCtrl = TextEditingController(text: firstName),
        lastNameCtrl = TextEditingController(text: lastName),
        emailCtrl = TextEditingController(text: email),
        workPhoneCtrl = TextEditingController(
          text: workPhone.replaceFirst(RegExp(r'^\+91\s*'), ''),
        ),
        mobileCtrl = TextEditingController(
          text: mobile.replaceFirst(RegExp(r'^\+91\s*'), ''),
        );

  String salutation;
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController workPhoneCtrl;
  final TextEditingController mobileCtrl;

  CustomerContactPerson toModel() {
    final work = workPhoneCtrl.text.trim();
    final mob = mobileCtrl.text.trim();
    return CustomerContactPerson(
      salutation: salutation,
      firstName: firstNameCtrl.text.trim(),
      lastName: lastNameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      workPhone: work.isEmpty ? '' : (work.startsWith('+91') ? work : '+91 $work'),
      mobile: mob.isEmpty ? '' : (mob.startsWith('+91') ? mob : '+91 $mob'),
    );
  }

  void dispose() {
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    emailCtrl.dispose();
    workPhoneCtrl.dispose();
    mobileCtrl.dispose();
  }
}

/// Full ERP New / Edit Customer form with all 4 tabbed sections:
/// `Other Details`, `Address` (Billing & Shipping), `Contact Persons`, `Remarks`.
class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({
    super.key,
    this.initialBeat,
    this.existingCustomer,
  });

  final String? initialBeat;
  final CustomerModel? existingCustomer;

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  static const List<String> _salutations = ['Mr.', 'Mrs.', 'Ms.', 'Dr.'];
  static const List<String> _currencies = [
    'INR - Indian Rupee',
    'USD - US Dollar',
  ];
  static const List<String> _accountsReceivableOptions = [
    'Accounts Receivable',
    'Trade Receivables',
  ];
  static const List<String> _paymentTermsOptions = [
    'Due on Receipt',
    'Net 15',
    'Net 30',
    'Net 45',
    'Net 60',
  ];
  static const List<String> _payWithinOptions = [
    'Same day (on receipt)',
    '7 days',
    '15 days',
    '30 days',
    '45 days',
  ];
  static const List<String> _countries = [
    'India',
    'United Arab Emirates',
    'Singapore',
    'United States',
  ];
  static const List<String> _indianStates = [
    '[33] - Tamil Nadu',
    '[29] - Karnataka',
    '[32] - Kerala',
    '[37] - Andhra Pradesh',
    '[36] - Telangana',
    '[27] - Maharashtra',
    '[07] - Delhi',
    '[24] - Gujarat',
  ];

  final _formKey = GlobalKey<FormState>();
  final _billingStateFieldKey = GlobalKey<FormFieldState<String?>>();
  final _shippingStateFieldKey = GlobalKey<FormFieldState<String?>>();

  // Card 1 controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _customerNumberController = TextEditingController();
  final _workPhoneController = TextEditingController();
  final _mobileController = TextEditingController();

  // Tab 0: Other Details controllers
  final _gstinController = TextEditingController();
  final _businessLegalNameController = TextEditingController();
  final _panController = TextEditingController();
  final _openingBalanceController = TextEditingController();
  final _creditLimitController = TextEditingController();

  // Tab 1: Billing Address controllers
  final _billingAttentionController = TextEditingController();
  final _addressController = TextEditingController();
  final _billingStreet2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _billingPhoneController = TextEditingController();
  final _billingFaxController = TextEditingController();
  final _billingMapController = TextEditingController();

  // Tab 1: Shipping Address controllers
  final _shippingAttentionController = TextEditingController();
  final _shippingAddressController = TextEditingController();
  final _shippingStreet2Controller = TextEditingController();
  final _shippingCityController = TextEditingController();
  final _shippingPinCodeController = TextEditingController();
  final _shippingPhoneController = TextEditingController();
  final _shippingFaxController = TextEditingController();
  final _shippingMapController = TextEditingController();

  // Tab 3: Remarks controller
  final _remarksController = TextEditingController();

  CustomerTier? _selectedTier = CustomerTier.tier1;
  String _customerType = 'Business';
  String _salutation = 'Mr.';
  late String _selectedBeat;
  String _selectedGstTreatment = 'Unregistered Business';
  String _taxPreference = 'Taxable';
  String _currency = _currencies.first;
  String _accountsReceivable = _accountsReceivableOptions.first;
  String _paymentTerms = _paymentTermsOptions.first;
  String _payWithin = _payWithinOptions.first;

  String _billingCountry = _countries.first;
  String? _billingState = _indianStates.first;
  bool _shippingSameAsBilling = false;
  String _shippingCountry = _countries.first;
  String? _shippingState;

  bool _customerNumberEditable = false;
  bool _displayNameEditedManually = false;
  int _activeTab = 0;

  final List<_ContactPersonDraft> _contactDrafts = [];
  final List<String> _documentNames = [];
  bool _initializedFromService = false;

  bool get _isEditing => widget.existingCustomer != null;
  bool get _requiresGstin => _selectedGstTreatment.startsWith('Registered');

  @override
  void initState() {
    super.initState();
    final existing = widget.existingCustomer;
    if (existing != null) {
      _selectedTier = existing.hasTier ? existing.tier : null;
      _customerType = existing.customerType;
      _salutation = _salutations.contains(existing.salutation)
          ? existing.salutation
          : _salutations.first;
      _firstNameController.text = existing.firstName;
      _lastNameController.text = existing.lastName;
      _companyNameController.text = existing.companyName;
      _displayNameController.text = existing.shopName;
      _displayNameEditedManually = true;
      _customerNumberController.text = existing.customerCode;
      _selectedBeat = existing.beat;
      _workPhoneController.text =
          existing.workPhone.replaceFirst(RegExp(r'^\+91\s*'), '');
      _mobileController.text =
          existing.phone.replaceFirst(RegExp(r'^\+91\s*'), '');

      _selectedGstTreatment = existing.gstTreatment.isNotEmpty
          ? existing.gstTreatment
          : 'Unregistered Business';
      _gstinController.text = existing.gstin;
      _businessLegalNameController.text = existing.businessLegalName;
      _panController.text = existing.pan;
      _taxPreference = existing.taxPreference;
      _currency = _currencies.contains(existing.currency)
          ? existing.currency
          : _currencies.first;
      _accountsReceivable =
          _accountsReceivableOptions.contains(existing.accountsReceivable)
              ? existing.accountsReceivable
              : _accountsReceivableOptions.first;
      _openingBalanceController.text = existing.openingBalance > 0
          ? existing.openingBalance.toStringAsFixed(2)
          : '';
      _creditLimitController.text = existing.creditLimit.toStringAsFixed(0);
      _paymentTerms = _paymentTermsOptions.contains(existing.paymentTerms)
          ? existing.paymentTerms
          : _paymentTermsOptions.first;
      _payWithin = _payWithinOptions.contains(existing.payWithin)
          ? existing.payWithin
          : _payWithinOptions.first;

      _billingAttentionController.text = existing.billingAttention;
      _billingCountry = _countries.contains(existing.billingCountry)
          ? existing.billingCountry
          : _countries.first;
      _addressController.text = existing.address;
      _billingStreet2Controller.text = existing.billingStreet2;
      _cityController.text = existing.city;
      _billingState = _indianStates.contains(existing.state)
          ? existing.state
          : (existing.state.isNotEmpty
              ? _indianStates.firstWhere(
                  (s) => s.toLowerCase().contains(existing.state.toLowerCase()),
                  orElse: () => _indianStates.first,
                )
              : _indianStates.first);
      _pinCodeController.text = existing.pinCode;
      _billingPhoneController.text =
          existing.billingPhone.replaceFirst(RegExp(r'^\+91\s*'), '');
      _billingFaxController.text = existing.billingFax;
      _billingMapController.text = existing.locationPin;

      _shippingSameAsBilling = existing.shippingSameAsBilling;
      _shippingAttentionController.text = existing.shippingAttention;
      _shippingCountry = _countries.contains(existing.shippingCountry)
          ? existing.shippingCountry
          : _countries.first;
      _shippingAddressController.text = existing.shippingAddress;
      _shippingStreet2Controller.text = existing.shippingStreet2;
      _shippingCityController.text = existing.shippingCity;
      _shippingState = _indianStates.contains(existing.shippingState)
          ? existing.shippingState
          : null;
      _shippingPinCodeController.text = existing.shippingPinCode;
      _shippingPhoneController.text =
          existing.shippingPhone.replaceFirst(RegExp(r'^\+91\s*'), '');
      _shippingFaxController.text = existing.shippingFax;
      _shippingMapController.text = existing.shippingMapLocation;

      _remarksController.text = existing.remarks;
      if (existing.contactPersons.isEmpty) {
        _contactDrafts.add(_ContactPersonDraft());
      } else {
        for (final cp in existing.contactPersons) {
          _contactDrafts.add(
            _ContactPersonDraft(
              salutation: _salutations.contains(cp.salutation)
                  ? cp.salutation
                  : _salutations.first,
              firstName: cp.firstName,
              lastName: cp.lastName,
              email: cp.email,
              workPhone: cp.workPhone,
              mobile: cp.mobile,
            ),
          );
        }
      }
      _documentNames.addAll(existing.documentNames);
    } else {
      _selectedBeat = widget.initialBeat ?? 'TARAMANI -1';
      _creditLimitController.text = '50000';
      _contactDrafts.add(_ContactPersonDraft());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromService) {
      _initializedFromService = true;
      final service = SalesScope.of(context);
      _customerNumberEditable = !service.autoGenerateCustomerNumber;
      if (!_isEditing) {
        _customerNumberController.text = service.nextCustomerNumber;
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _companyNameController.dispose();
    _displayNameController.dispose();
    _customerNumberController.dispose();
    _workPhoneController.dispose();
    _mobileController.dispose();
    _gstinController.dispose();
    _businessLegalNameController.dispose();
    _panController.dispose();
    _openingBalanceController.dispose();
    _creditLimitController.dispose();
    _billingAttentionController.dispose();
    _addressController.dispose();
    _billingStreet2Controller.dispose();
    _cityController.dispose();
    _pinCodeController.dispose();
    _billingPhoneController.dispose();
    _billingFaxController.dispose();
    _billingMapController.dispose();
    _shippingAttentionController.dispose();
    _shippingAddressController.dispose();
    _shippingStreet2Controller.dispose();
    _shippingCityController.dispose();
    _shippingPinCodeController.dispose();
    _shippingPhoneController.dispose();
    _shippingFaxController.dispose();
    _shippingMapController.dispose();
    _remarksController.dispose();
    for (final d in _contactDrafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _syncDisplayName() {
    if (_displayNameEditedManually) return;
    final company = _companyNameController.text.trim();
    final fullName = [
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
    ].where((s) => s.isNotEmpty).join(' ');
    final candidate = company.isNotEmpty ? company : fullName;
    if (candidate.isNotEmpty) {
      _displayNameController.text = candidate;
    }
  }

  void _copyBillingToShipping() {
    _shippingAttentionController.text = _billingAttentionController.text;
    _shippingCountry = _billingCountry;
    _shippingAddressController.text = _addressController.text;
    _shippingStreet2Controller.text = _billingStreet2Controller.text;
    _shippingCityController.text = _cityController.text;
    _shippingState = _billingState;
    _shippingPinCodeController.text = _pinCodeController.text;
    _shippingPhoneController.text = _billingPhoneController.text;
    _shippingFaxController.text = _billingFaxController.text;
    _shippingMapController.text = _billingMapController.text;
  }

  Future<void> _openCustomerNumberPreferencesDialog() async {
    final service = SalesScope.of(context);
    final result = await showDialog<_CustomerNumberPrefResult>(
      context: context,
      builder: (_) => _CustomerNumberPreferencesDialog(
        customerCount: service.customers.length,
        initialAutoGenerate: service.autoGenerateCustomerNumber,
        initialPrefix: service.customerNumberPrefix,
        previewBuilder: service.previewNextCustomerNumber,
      ),
    );
    if (result == null || !mounted) return;
    service.updateCustomerNumberPreferences(
      autoGenerate: result.autoGenerate,
      prefix: result.prefix,
    );
    setState(() {
      _customerNumberEditable = !result.autoGenerate;
      if (result.autoGenerate && !_isEditing) {
        _customerNumberController.text = service.nextCustomerNumber;
      }
    });
    AppFeedback.showMessage(
      context,
      result.autoGenerate
          ? 'Auto-generate enabled (${service.nextCustomerNumber}).'
          : 'Manual customer numbering enabled.',
      isSuccess: true,
    );
  }

  Future<void> _openAddGstTreatmentDialog() async {
    final service = SalesScope.of(context);
    final added = await showDialog<String>(
      context: context,
      builder: (_) => _AddGstTreatmentDialog(
        existingTitles: service.gstTreatments.map((e) => e.title).toList(),
      ),
    );
    if (added == null || added.trim().isEmpty || !mounted) return;
    final normalized = added.trim();
    service.addGstTreatment(normalized);
    setState(() => _selectedGstTreatment = normalized);
    AppFeedback.showMessage(
      context,
      'Added "$normalized" to GST Treatment list.',
      isSuccess: true,
    );
  }

  Future<void> _openGstPrefillDialog() async {
    final service = SalesScope.of(context);
    final suggestions = service.customers
        .map((c) => c.gstin.trim())
        .where((g) => g.isNotEmpty)
        .toSet()
        .toList();
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _GstPrefillDialog(
        initialGstin: _gstinController.text,
        suggestions: suggestions,
      ),
    );
    if (result == null || result.length < 15 || !mounted) return;

    setState(() {
      _selectedGstTreatment = 'Registered Business - Regular';
      _gstinController.text = result;
      _panController.text = result.substring(2, 12);
      if (_businessLegalNameController.text.trim().isEmpty) {
        _businessLegalNameController.text =
            _companyNameController.text.trim().isNotEmpty
                ? _companyNameController.text.trim().toUpperCase()
                : 'GST VERIFIED ENTERPRISE';
      }
      if (_companyNameController.text.trim().isEmpty) {
        _companyNameController.text = _businessLegalNameController.text;
      }
      _syncDisplayName();
      if (result.startsWith('33')) {
        _billingState = '[33] - Tamil Nadu';
      }
      _activeTab = 0;
    });
    AppFeedback.showMessage(
      context,
      'Prefilled GSTIN / UIN, Business Legal Name & PAN from $result.',
      isSuccess: true,
    );
  }

  void _attachSampleDocument() {
    if (_documentNames.length >= 10) {
      AppFeedback.showMessage(
        context,
        'Maximum of 10 files allowed.',
        isError: true,
      );
      return;
    }
    setState(() {
      _documentNames.add('Customer_Doc_${_documentNames.length + 1}.pdf');
    });
  }

  void _saveCustomer() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    String formatPhone(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return '';
      return t.startsWith('+91') ? t : '+91 $t';
    }

    final formattedMobile = formatPhone(_mobileController.text);
    final formattedWork = formatPhone(_workPhoneController.text);
    final openingBal =
        double.tryParse(_openingBalanceController.text.trim()) ?? 0.0;
    final creditLimit =
        double.tryParse(_creditLimitController.text.trim()) ?? 50000.0;

    final resolvedContactName = [
      _salutation,
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
    ].where((s) => s.isNotEmpty).join(' ');

    final contactPersons = _contactDrafts
        .map((d) => d.toModel())
        .where((c) =>
            c.firstName.isNotEmpty ||
            c.lastName.isNotEmpty ||
            c.email.isNotEmpty ||
            c.mobile.isNotEmpty)
        .toList(growable: false);

    if (_shippingSameAsBilling) {
      _copyBillingToShipping();
    }

    final service = SalesScope.of(context);
    final existing = widget.existingCustomer;

    if (existing != null) {
      final updated = service.updateCustomer(
        existing.copyWith(
          customerCode: _customerNumberController.text.trim(),
          shopName: _displayNameController.text.trim(),
          contactName: resolvedContactName.isNotEmpty
              ? resolvedContactName
              : existing.contactName,
          phone: formattedMobile.isNotEmpty ? formattedMobile : existing.phone,
          workPhone: formattedWork,
          beat: _selectedBeat,
          tier: existing.tier,
          hasTier: existing.hasTier,
          customerType: _customerType,
          salutation: _salutation,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          companyName: _companyNameController.text.trim(),
          gstTreatment: _selectedGstTreatment,
          gstin: _requiresGstin ? _gstinController.text.trim() : '',
          businessLegalName: _requiresGstin
              ? _businessLegalNameController.text.trim()
              : '',
          pan: _panController.text.trim(),
          taxPreference: _taxPreference,
          currency: _currency,
          accountsReceivable: _accountsReceivable,
          openingBalance: openingBal,
          creditLimit: creditLimit,
          paymentTerms: _paymentTerms,
          payWithin: _payWithin,
          billingAttention: _billingAttentionController.text.trim(),
          billingCountry: _billingCountry,
          address: _addressController.text.trim(),
          billingStreet2: _billingStreet2Controller.text.trim(),
          city: _cityController.text.trim().isNotEmpty
              ? _cityController.text.trim()
              : _selectedBeat,
          state: _billingState ?? '',
          pinCode: _pinCodeController.text.trim(),
          billingPhone: formatPhone(_billingPhoneController.text),
          billingFax: _billingFaxController.text.trim(),
          locationPin: _billingMapController.text.trim(),
          shippingSameAsBilling: _shippingSameAsBilling,
          shippingAttention: _shippingAttentionController.text.trim(),
          shippingCountry: _shippingCountry,
          shippingAddress: _shippingAddressController.text.trim(),
          shippingStreet2: _shippingStreet2Controller.text.trim(),
          shippingCity: _shippingCityController.text.trim(),
          shippingState: _shippingState ?? '',
          shippingPinCode: _shippingPinCodeController.text.trim(),
          shippingPhone: formatPhone(_shippingPhoneController.text),
          shippingFax: _shippingFaxController.text.trim(),
          shippingMapLocation: _shippingMapController.text.trim(),
          remarks: _remarksController.text.trim(),
          contactPersons: List.unmodifiable(contactPersons),
          documentNames: List.unmodifiable(_documentNames),
        ),
      );
      AppFeedback.showMessage(
        context,
        '${updated.shopName} updated.',
        isSuccess: true,
      );
      Navigator.of(context).pop(updated);
      return;
    }

    final created = service.addCustomer(
      shopName: _displayNameController.text.trim(),
      customerCode: _customerNumberController.text.trim(),
      contactName: resolvedContactName,
      phone: formattedMobile,
      workPhone: formattedWork,
      beat: _selectedBeat,
      tier: _selectedTier ?? CustomerTier.tier1,
      hasTier: _selectedTier != null,
      customerType: _customerType,
      salutation: _salutation,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      companyName: _companyNameController.text.trim(),
      gstTreatment: _selectedGstTreatment,
      gstin: _requiresGstin ? _gstinController.text.trim() : '',
      businessLegalName:
          _requiresGstin ? _businessLegalNameController.text.trim() : '',
      pan: _panController.text.trim(),
      taxPreference: _taxPreference,
      currency: _currency,
      accountsReceivable: _accountsReceivable,
      openingBalance: openingBal,
      creditLimit: creditLimit,
      paymentTerms: _paymentTerms,
      payWithin: _payWithin,
      billingAttention: _billingAttentionController.text.trim(),
      billingCountry: _billingCountry,
      address: _addressController.text.trim(),
      billingStreet2: _billingStreet2Controller.text.trim(),
      city: _cityController.text.trim(),
      state: _billingState ?? '',
      pinCode: _pinCodeController.text.trim(),
      billingPhone: formatPhone(_billingPhoneController.text),
      billingFax: _billingFaxController.text.trim(),
      locationPin: _billingMapController.text.trim(),
      shippingSameAsBilling: _shippingSameAsBilling,
      shippingAttention: _shippingAttentionController.text.trim(),
      shippingCountry: _shippingCountry,
      shippingAddress: _shippingAddressController.text.trim(),
      shippingStreet2: _shippingStreet2Controller.text.trim(),
      shippingCity: _shippingCityController.text.trim(),
      shippingState: _shippingState ?? '',
      shippingPinCode: _shippingPinCodeController.text.trim(),
      shippingPhone: formatPhone(_shippingPhoneController.text),
      shippingFax: _shippingFaxController.text.trim(),
      shippingMapLocation: _shippingMapController.text.trim(),
      remarks: _remarksController.text.trim(),
      contactPersons: contactPersons,
      documentNames: _documentNames,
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
      appBar: GiantMerchantsAppBar(
        title: _isEditing ? 'Edit Customer' : 'New Customer',
        showLogo: false,
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 640;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top GSTIN Prefill Banner
                  AntCard(
                    onTap: _openGstPrefillDialog,
                    backgroundColor: AppColors.brandGoldSurface,
                    borderColor: AppColors.brandGoldBorder,
                    borderRadius: AppSpacing.radiusMd,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.brandForestSurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.badge_outlined,
                            size: 16,
                            color: AppColors.brandForestGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "Prefill Customer details from the GST portal using the Customer's GSTIN.",
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.colorTextBody,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Prefill ›',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandGoldDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Card 1: Primary Customer Info
                  AntCard(
                    borderRadius: AppSpacing.radiusLg,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Customer Tier',
                          tooltip:
                              'Assign Tier 1–3 wholesale pricing floor for this customer',
                          helper: _isEditing
                              ? 'Customer tier cannot be edited for existing customers.'
                              : 'Without a tier, salespeople cannot place sales app orders for this customer.',
                          field: _isEditing
                              ? InputDecorator(
                                  key: const Key('customer_tier_dropdown'),
                                  decoration: const InputDecoration(
                                    fillColor: AppColors.brandGoldSurface,
                                    suffixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 16,
                                      color: AppColors.colorTextQuaternary,
                                    ),
                                  ),
                                  child: _buildTierOptionRow(_selectedTier),
                                )
                              : DropdownButtonFormField<CustomerTier?>(
                                  key: const Key('customer_tier_dropdown'),
                                  initialValue: _selectedTier,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    hintText: 'Select a tier',
                                  ),
                                  items: [
                                    DropdownMenuItem<CustomerTier?>(
                                      value: null,
                                      child: _buildTierOptionRow(null),
                                    ),
                                    ...CustomerTier.values.map(
                                      (tier) =>
                                          DropdownMenuItem<CustomerTier?>(
                                        value: tier,
                                        child: _buildTierOptionRow(tier),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _selectedTier = value),
                                ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Customer Type',
                          tooltip: 'Business entity or individual buyer',
                          field: Row(
                            children: [
                              _ErpRadioOption(
                                label: 'Business',
                                selected: _customerType == 'Business',
                                onTap: () =>
                                    setState(() => _customerType = 'Business'),
                              ),
                              const SizedBox(width: 20),
                              _ErpRadioOption(
                                label: 'Individual',
                                selected: _customerType == 'Individual',
                                onTap: () => setState(
                                    () => _customerType = 'Individual'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Primary Contact',
                          tooltip: 'Main store owner or buyer contact name',
                          field: isWide
                              ? Row(
                                  children: [
                                    SizedBox(
                                      width: 96,
                                      child: _buildSalutationDropdown(),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: _buildFirstNameField()),
                                    const SizedBox(width: 8),
                                    Expanded(child: _buildLastNameField()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 88,
                                          child: _buildSalutationDropdown(),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: _buildFirstNameField()),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    _buildLastNameField(),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Company Name',
                          field: TextFormField(
                            controller: _companyNameController,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _syncDisplayName(),
                            decoration: const InputDecoration(
                              hintText: 'Legal or business name',
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Display Name',
                          isRequired: true,
                          tooltip: 'Shop or customer name displayed in app',
                          field: TextFormField(
                            key: const Key('add_customer_shop_input'),
                            controller: _displayNameController,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _displayNameEditedManually = true,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Please enter display / shop name'
                                : null,
                            decoration: const InputDecoration(
                              hintText: 'Select or type to add',
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Customer Number',
                          isRequired: true,
                          field: TextFormField(
                            controller: _customerNumberController,
                            readOnly: !_customerNumberEditable,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Customer number is required'
                                : null,
                            decoration: InputDecoration(
                              fillColor: _customerNumberEditable
                                  ? AppColors.colorBgContainer
                                  : AppColors.brandGoldSurface,
                              suffixIcon: IconButton(
                                key: const Key('customer_number_settings_btn'),
                                tooltip:
                                    'Configure customer number preferences',
                                onPressed:
                                    _openCustomerNumberPreferencesDialog,
                                icon: Icon(
                                  Icons.settings_outlined,
                                  size: 18,
                                  color: _customerNumberEditable
                                      ? AppColors.brandForestGreen
                                      : AppColors.brandGoldDeep,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Beat',
                          isRequired: true,
                          helper:
                              'Salespeople see this customer in the app when they select this beat.',
                          field: DropdownButtonFormField<String>(
                            initialValue: _selectedBeat,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.colorTextQuaternary,
                            ),
                            items: beats
                                .map(
                                  (beat) => DropdownMenuItem<String>(
                                    value: beat,
                                    child: Text(
                                      beat,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.colorText,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedBeat = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ErpFormRow(
                          isWide: isWide,
                          label: 'Phone',
                          field: isWide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _PhonePrefixField(
                                        controller: _workPhoneController,
                                        hintText: 'Work Phone',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _PhonePrefixField(
                                        key: const Key(
                                            'add_customer_mobile_input'),
                                        controller: _mobileController,
                                        hintText: 'Mobile',
                                        requiredMobile: true,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _PhonePrefixField(
                                      controller: _workPhoneController,
                                      hintText: 'Work Phone',
                                    ),
                                    const SizedBox(height: 10),
                                    _PhonePrefixField(
                                      key: const Key(
                                          'add_customer_mobile_input'),
                                      controller: _mobileController,
                                      hintText: 'Mobile',
                                      requiredMobile: true,
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Card 2: Tabbed Details Section
                  AntCard(
                    borderRadius: AppSpacing.radiusLg,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Responsive tab bar so all 4 tab titles remain readable on mobile
                        Wrap(
                          spacing: isWide ? 22 : 12,
                          runSpacing: 4,
                          children: [
                            _ErpTabItem(
                              label: 'Other Details',
                              selected: _activeTab == 0,
                              onTap: () => setState(() => _activeTab = 0),
                            ),
                            _ErpTabItem(
                              label: 'Address',
                              selected: _activeTab == 1,
                              onTap: () => setState(() => _activeTab = 1),
                            ),
                            _ErpTabItem(
                              label: 'Contact Persons',
                              selected: _activeTab == 2,
                              onTap: () => setState(() => _activeTab = 2),
                            ),
                            _ErpTabItem(
                              label: 'Remarks',
                              selected: _activeTab == 3,
                              onTap: () => setState(() => _activeTab = 3),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        const SizedBox(height: 10),
                        switch (_activeTab) {
                          0 => _buildOtherDetailsTab(isWide),
                          1 => _buildAddressTab(constraints.maxWidth >= 720),
                          2 => _buildContactPersonsTab(
                              constraints.maxWidth >= 760,
                            ),
                          _ => _buildRemarksTab(isWide),
                        },
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bottom Save & Cancel actions
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.colorText,
                              side:
                                  const BorderSide(color: AppColors.colorBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            key: const Key('save_customer_btn'),
                            onPressed: _saveCustomer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandForestGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              _isEditing ? 'Update Customer' : 'Save Customer',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 0: Other Details (GST Treatment, GSTIN / UIN, Business Legal Name, PAN, etc.)
  // ---------------------------------------------------------------------------
  Widget _buildOtherDetailsTab(bool isWide) {
    final gstOptions = SalesScope.of(context).gstTreatments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ErpFormRow(
          isWide: isWide,
          label: 'GST Treatment',
          isRequired: true,
          field: _GstTreatmentDropdown(
            options: gstOptions,
            selectedValue: _selectedGstTreatment,
            onSelected: (val) => setState(() => _selectedGstTreatment = val),
            onAddNewTap: _openAddGstTreatmentDialog,
          ),
        ),
        if (_requiresGstin) ...[
          const SizedBox(height: 14),
          _ErpFormRow(
            isWide: isWide,
            label: 'GSTIN / UIN',
            isRequired: true,
            field: TextFormField(
              key: const Key('add_customer_gstin_input'),
              controller: _gstinController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 15,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                LengthLimitingTextInputFormatter(15),
              ],
              validator: (v) {
                if (!_requiresGstin) return null;
                if (v == null || v.trim().length < 15) {
                  return 'Enter valid 15-character GSTIN / UIN';
                }
                return null;
              },
              decoration: const InputDecoration(
                counterText: '',
                hintText: 'e.g. 33AILPA0279N1Z6',
              ),
            ),
          ),
          const SizedBox(height: 14),
          _ErpFormRow(
            isWide: isWide,
            label: 'Business Legal Name',
            field: TextFormField(
              key: const Key('add_customer_legal_name_input'),
              controller: _businessLegalNameController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Registered business legal name',
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'PAN',
          tooltip: '10-character PAN number',
          field: TextFormField(
            controller: _panController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 10,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (v) {
              final text = (v ?? '').trim().toUpperCase();
              if (text.isEmpty) return null;
              if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(text)) {
                return 'Enter valid 10-character PAN (e.g. AILPA0279N)';
              }
              return null;
            },
            decoration: const InputDecoration(
              counterText: '',
              hintText: 'e.g. AILPA0279N',
            ),
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Tax Preference',
          isRequired: true,
          field: Row(
            children: [
              _ErpRadioOption(
                label: 'Taxable',
                selected: _taxPreference == 'Taxable',
                onTap: () => setState(() => _taxPreference = 'Taxable'),
              ),
              const SizedBox(width: 20),
              _ErpRadioOption(
                label: 'Tax Exempt',
                selected: _taxPreference == 'Tax Exempt',
                onTap: () => setState(() => _taxPreference = 'Tax Exempt'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Currency',
          field: DropdownButtonFormField<String>(
            initialValue: _currency,
            isExpanded: true,
            items: _currencies
                .map(
                  (c) => DropdownMenuItem<String>(
                    value: c,
                    child: Text(c, style: const TextStyle(fontSize: 13.5)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _currency = v);
            },
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Accounts Receivable',
          tooltip: 'Ledger account tracking customer receivables',
          field: DropdownButtonFormField<String>(
            initialValue: _accountsReceivable,
            isExpanded: true,
            items: _accountsReceivableOptions
                .map(
                  (a) => DropdownMenuItem<String>(
                    value: a,
                    child: Text(a, style: const TextStyle(fontSize: 13.5)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _accountsReceivable = v);
            },
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Opening Balance',
          tooltip: 'Existing balance brought forward',
          field: _InrPrefixField(
            controller: _openingBalanceController,
            hintText: '0.00',
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Credit Limit',
          tooltip: 'Maximum credit exposure allowed for customer',
          field: _InrPrefixField(
            controller: _creditLimitController,
            hintText: '50000',
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Payment Terms',
          field: DropdownButtonFormField<String>(
            initialValue: _paymentTerms,
            isExpanded: true,
            items: _paymentTermsOptions
                .map(
                  (p) => DropdownMenuItem<String>(
                    value: p,
                    child: Text(p, style: const TextStyle(fontSize: 13.5)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _paymentTerms = v);
            },
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Pay within',
          helper:
              'Payment is due the day the goods are received. Type any number of days (e.g. 20) to allow more time.',
          field: DropdownButtonFormField<String>(
            initialValue: _payWithin,
            isExpanded: true,
            items: _payWithinOptions
                .map(
                  (p) => DropdownMenuItem<String>(
                    value: p,
                    child: Text(p, style: const TextStyle(fontSize: 13.5)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _payWithin = v);
            },
          ),
        ),
        const SizedBox(height: 14),
        _ErpFormRow(
          isWide: isWide,
          label: 'Documents',
          helper: 'You can upload a maximum of 10 files, 1 MB each',
          field: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: _attachSampleDocument,
                icon: const Icon(Icons.upload_file_outlined, size: 16),
                label: const Text('Upload File'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandForestGreen,
                  side: const BorderSide(color: AppColors.colorBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
              if (_documentNames.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _documentNames
                      .asMap()
                      .entries
                      .map(
                        (e) => Chip(
                          label: Text(
                            e.value,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          deleteIcon: const Icon(Icons.close_rounded, size: 14),
                          onDeleted: () =>
                              setState(() => _documentNames.removeAt(e.key)),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 1: Address (Billing Address & Shipping Address)
  // ---------------------------------------------------------------------------
  Widget _buildAddressTab(bool twoColumns) {
    final billingSection = _buildAddressBlock(
      title: 'Billing Address',
      isWideLabels: twoColumns,
      attentionCtrl: _billingAttentionController,
      country: _billingCountry,
      onCountryChanged: (v) => setState(() => _billingCountry = v),
      street1Key: const Key('add_customer_address_input'),
      street1Ctrl: _addressController,
      street2Ctrl: _billingStreet2Controller,
      cityCtrl: _cityController,
      stateValue: _billingState,
      stateFieldKey: _billingStateFieldKey,
      onStateChanged: (v) => setState(() => _billingState = v),
      pinKey: const Key('add_customer_pincode_input'),
      pinCtrl: _pinCodeController,
      phoneCtrl: _billingPhoneController,
      faxCtrl: _billingFaxController,
      mapCtrl: _billingMapController,
      onAttachMap: () {
        final raw = _billingMapController.text.trim();
        if (raw.isEmpty) {
          _billingMapController.text = '13.0827, 80.2707';
        }
        AppFeedback.showMessage(
          context,
          'Billing map location attached.',
          isSuccess: true,
        );
      },
    );

    final shippingSection = _buildAddressBlock(
      title: 'Shipping Address',
      isWideLabels: twoColumns,
      trailingHeader: InkWell(
        key: const Key('same_as_billing_checkbox'),
        onTap: () {
          setState(() {
            _shippingSameAsBilling = !_shippingSameAsBilling;
            if (_shippingSameAsBilling) {
              _copyBillingToShipping();
            }
          });
        },
        borderRadius: BorderRadius.circular(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _shippingSameAsBilling
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: _shippingSameAsBilling
                  ? AppColors.brandForestGreen
                  : AppColors.colorTextTertiary,
            ),
            const SizedBox(width: 6),
            const Text(
              'Same as billing address',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.colorTextBody,
              ),
            ),
          ],
        ),
      ),
      enabled: !_shippingSameAsBilling,
      attentionCtrl: _shippingAttentionController,
      country: _shippingCountry,
      onCountryChanged: (v) => setState(() => _shippingCountry = v),
      street1Ctrl: _shippingAddressController,
      street2Ctrl: _shippingStreet2Controller,
      cityCtrl: _shippingCityController,
      stateValue: _shippingState,
      stateFieldKey: _shippingStateFieldKey,
      onStateChanged: (v) => setState(() => _shippingState = v),
      pinCtrl: _shippingPinCodeController,
      phoneCtrl: _shippingPhoneController,
      faxCtrl: _shippingFaxController,
      mapCtrl: _shippingMapController,
      onAttachMap: () {
        final raw = _shippingMapController.text.trim();
        if (raw.isEmpty) {
          _shippingMapController.text = '13.0827, 80.2707';
        }
        AppFeedback.showMessage(
          context,
          'Shipping map location attached.',
          isSuccess: true,
        );
      },
    );

    if (twoColumns) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: billingSection),
          const SizedBox(width: 24),
          Expanded(child: shippingSection),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        billingSection,
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Divider(),
        ),
        shippingSection,
      ],
    );
  }

  Widget _buildAddressBlock({
    required String title,
    required bool isWideLabels,
    Widget? trailingHeader,
    bool enabled = true,
    required TextEditingController attentionCtrl,
    required String country,
    required ValueChanged<String> onCountryChanged,
    Key? street1Key,
    required TextEditingController street1Ctrl,
    required TextEditingController street2Ctrl,
    required TextEditingController cityCtrl,
    required String? stateValue,
    GlobalKey<FormFieldState<String?>>? stateFieldKey,
    required ValueChanged<String?> onStateChanged,
    Key? pinKey,
    required TextEditingController pinCtrl,
    required TextEditingController phoneCtrl,
    required TextEditingController faxCtrl,
    required TextEditingController mapCtrl,
    required VoidCallback onAttachMap,
  }) {
    return AbsorbPointer(
      absorbing: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorTextHeading,
                  ),
                ),
                ?trailingHeader,
              ],
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Attention',
              field: TextFormField(
                controller: attentionCtrl,
                decoration: const InputDecoration(hintText: 'Contact attention'),
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Country/Region',
              field: DropdownButtonFormField<String>(
                initialValue: country,
                isExpanded: true,
                items: _countries
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c,
                        child: Text(c, style: const TextStyle(fontSize: 13.5)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onCountryChanged(v);
                },
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Address',
              field: Column(
                children: [
                  TextFormField(
                    key: street1Key,
                    controller: street1Ctrl,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Street 1'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: street2Ctrl,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Street 2'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'City',
              field: TextFormField(
                controller: cityCtrl,
                decoration: const InputDecoration(hintText: 'e.g. Salem'),
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'State',
              field: DropdownButtonFormField<String?>(
                key: stateFieldKey,
                initialValue: stateValue,
                isExpanded: true,
                decoration: const InputDecoration(hintText: 'Select state'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      'Select state',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.colorTextQuaternary,
                      ),
                    ),
                  ),
                  ..._indianStates.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s,
                      child: Text(s, style: const TextStyle(fontSize: 13.5)),
                    ),
                  ),
                ],
                onChanged: onStateChanged,
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Pin Code',
              field: TextFormField(
                key: pinKey,
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty) return null;
                  if (text.length != 6) {
                    return 'Enter valid 6-digit PIN code';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: 'e.g. 636001',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Phone',
              field: _PhonePrefixField(
                controller: phoneCtrl,
                hintText: 'Phone',
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Fax Number',
              field: TextFormField(
                controller: faxCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: 'Fax number'),
              ),
            ),
            const SizedBox(height: 12),
            _ErpFormRow(
              isWide: isWideLabels,
              label: 'Map Location',
              tooltip: 'Google Maps URL or latitude, longitude coordinates',
              field: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: mapCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Paste Google Maps link or lat, lng',
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: onAttachMap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brandForestGreen,
                        backgroundColor: AppColors.brandGoldSurface,
                        side: const BorderSide(color: AppColors.brandGoldBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                      ),
                      child: const Text(
                        'Attach',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 2: Contact Persons (Inline editable table / mobile cards)
  // ---------------------------------------------------------------------------
  Widget _buildContactPersonsTab(bool isTableLayout) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.colorBgLayout,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.brandGoldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isTableLayout) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('#', style: _tableHeaderStyle),
                  ),
                  SizedBox(width: 8),
                  SizedBox(
                    width: 84,
                    child: Text('SALUTATION', style: _tableHeaderStyle),
                  ),
                  SizedBox(width: 8),
                  Expanded(child: Text('FIRST NAME', style: _tableHeaderStyle)),
                  SizedBox(width: 8),
                  Expanded(child: Text('LAST NAME', style: _tableHeaderStyle)),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Text('EMAIL ADDRESS', style: _tableHeaderStyle),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Text('WORK PHONE', style: _tableHeaderStyle),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Text('MOBILE', style: _tableHeaderStyle),
                  ),
                  SizedBox(width: 36),
                ],
              ),
            ),
            const Divider(height: 10),
          ],
          ..._contactDrafts.asMap().entries.map((entry) {
            final index = entry.key;
            final draft = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: isTableLayout
                  ? _buildContactTableRow(index, draft)
                  : _buildContactMobileCard(index, draft),
            );
          }),
          OutlinedButton.icon(
            key: const Key('add_contact_person_btn'),
            onPressed: () =>
                setState(() => _contactDrafts.add(_ContactPersonDraft())),
            icon: const Icon(Icons.add_circle_rounded, size: 16),
            label: const Text('Add Contact Person'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.brandForestGreen,
              backgroundColor: AppColors.colorBgContainer,
              side: const BorderSide(color: AppColors.brandGoldBorder),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _tableHeaderStyle = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    color: AppColors.colorTextSecondary,
    letterSpacing: 0.4,
  );

  Widget _buildContactTableRow(int index, _ContactPersonDraft draft) {
    return Container(
      key: ValueKey(draft),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.brandGoldSurface,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.brandGoldDeep,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: DropdownButtonFormField<String>(
              initialValue: draft.salutation,
              isExpanded: true,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              ),
              items: _salutations
                  .map(
                    (s) => DropdownMenuItem<String>(
                      value: s,
                      child: Text(s, style: const TextStyle(fontSize: 12.5)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => draft.salutation = v);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: draft.firstNameCtrl,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'First name',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: draft.lastNameCtrl,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Last name',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: draft.emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'name@company.com',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _PhonePrefixField(
              controller: draft.workPhoneCtrl,
              hintText: 'Work phone',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _PhonePrefixField(
              controller: draft.mobileCtrl,
              hintText: 'Mobile',
            ),
          ),
          IconButton(
            tooltip: 'Remove contact person',
            onPressed: _contactDrafts.length > 1
                ? () {
                    final removed = _contactDrafts[index];
                    setState(() {
                      _contactDrafts.removeAt(index);
                    });
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => removed.dispose(),
                    );
                  }
                : null,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: _contactDrafts.length > 1
                  ? AppColors.colorError
                  : AppColors.colorTextQuaternary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactMobileCard(int index, _ContactPersonDraft draft) {
    return Container(
      key: ValueKey(draft),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.brandGoldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.brandGoldSurface,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandGoldDeep,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Contact Person',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorTextHeading,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Remove contact person',
                onPressed: _contactDrafts.length > 1
                    ? () {
                        final removed = _contactDrafts[index];
                        setState(() {
                          _contactDrafts.removeAt(index);
                        });
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => removed.dispose(),
                        );
                      }
                    : null,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: _contactDrafts.length > 1
                      ? AppColors.colorError
                      : AppColors.colorTextQuaternary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 84,
                child: DropdownButtonFormField<String>(
                  initialValue: draft.salutation,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  items: _salutations
                      .map(
                        (s) => DropdownMenuItem<String>(
                          value: s,
                          child: Text(s, style: const TextStyle(fontSize: 13)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => draft.salutation = v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: draft.firstNameCtrl,
                  decoration: const InputDecoration(hintText: 'First name'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: draft.lastNameCtrl,
            decoration: const InputDecoration(hintText: 'Last name'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: draft.emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'name@company.com'),
          ),
          const SizedBox(height: 8),
          _PhonePrefixField(
            controller: draft.workPhoneCtrl,
            hintText: 'Work phone',
          ),
          const SizedBox(height: 8),
          _PhonePrefixField(
            controller: draft.mobileCtrl,
            hintText: 'Mobile',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 3: Remarks (For Internal Use) with 0 / 1000 counter
  // ---------------------------------------------------------------------------
  Widget _buildRemarksTab(bool isWide) {
    return _ErpFormRow(
      isWide: isWide,
      label: 'Remarks (For Internal Use)',
      field: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _remarksController,
        builder: (context, value, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextFormField(
                key: const Key('add_customer_remarks_input'),
                controller: _remarksController,
                minLines: 4,
                maxLines: 6,
                maxLength: 1000,
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: 'Internal remarks about this customer...',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${value.text.length} / 1000',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.colorTextSecondary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTierOptionRow(CustomerTier? tier) {
    if (tier == null) {
      return const Text(
        'No tier',
        style: TextStyle(
          fontSize: 13.5,
          color: AppColors.colorTextSecondary,
        ),
      );
    }
    final description = tier == CustomerTier.tier1
        ? 'Lowest wholesale pricing'
        : tier == CustomerTier.tier2
            ? 'Standard wholesale pricing'
            : 'Retail / regular pricing';
    return Row(
      children: [
        AntTag(
          label: tier.label,
          tone: AntTag.toneForTier(tier),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.colorTextSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSalutationDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _salutation,
      isExpanded: true,
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      ),
      items: _salutations
          .map(
            (s) => DropdownMenuItem<String>(
              value: s,
              child: Text(s, style: const TextStyle(fontSize: 13.5)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _salutation = v);
      },
    );
  }

  Widget _buildFirstNameField() {
    return TextFormField(
      controller: _firstNameController,
      textInputAction: TextInputAction.next,
      onChanged: (_) => _syncDisplayName(),
      decoration: const InputDecoration(hintText: 'First Name'),
    );
  }

  Widget _buildLastNameField() {
    return TextFormField(
      controller: _lastNameController,
      textInputAction: TextInputAction.next,
      onChanged: (_) => _syncDisplayName(),
      decoration: const InputDecoration(hintText: 'Last Name'),
    );
  }
}

class _ErpFormRow extends StatelessWidget {
  const _ErpFormRow({
    required this.isWide,
    required this.label,
    required this.field,
    this.isRequired = false,
    this.tooltip,
    this.helper,
  });

  final bool isWide;
  final String label;
  final Widget field;
  final bool isRequired;
  final String? tooltip;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final labelWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.colorTextBody,
            ),
          ),
        ),
        if (tooltip != null) ...[
          const SizedBox(width: 4),
          Tooltip(
            message: tooltip!,
            child: const Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: AppColors.brandGoldDeep,
            ),
          ),
        ],
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(
              color: AppColors.colorError,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );

    final fieldColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        if (helper != null) ...[
          const SizedBox(height: 4),
          Text(
            helper!,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.colorTextSecondary,
              height: 1.3,
            ),
          ),
        ],
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Padding(
              padding: const EdgeInsets.only(top: 11, right: 12),
              child: labelWidget,
            ),
          ),
          Expanded(child: fieldColumn),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelWidget,
        const SizedBox(height: 6),
        fieldColumn,
      ],
    );
  }
}

class _ErpRadioOption extends StatelessWidget {
  const _ErpRadioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: selected
                  ? AppColors.brandGoldDeep
                  : AppColors.colorTextTertiary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: AppColors.colorText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErpTabItem extends StatelessWidget {
  const _ErpTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color:
                  selected ? AppColors.brandForestGreen : Colors.transparent,
              width: 2.2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? AppColors.brandForestGreen
                : AppColors.colorTextSecondary,
          ),
        ),
      ),
    );
  }
}

class _PhonePrefixField extends StatelessWidget {
  const _PhonePrefixField({
    super.key,
    required this.controller,
    required this.hintText,
    this.requiredMobile = false,
  });

  final TextEditingController controller;
  final String hintText;
  final bool requiredMobile;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (val) {
        final text = controller.text.trim();
        if (requiredMobile && text.isEmpty) {
          return 'Mobile number is required';
        }
        if (text.isNotEmpty && text.length != 10) {
          return 'Enter valid 10-digit number';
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
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.colorBgContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.colorBgLayout,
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
                        fontSize: 13.5,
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
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      onChanged: (val) => fieldState.didChange(val),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.colorText,
                      ),
                      decoration: InputDecoration(
                        hintText: hintText,
                        counterText: '',
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: 5),
              Text(
                fieldState.errorText ?? '',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.colorError,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _InrPrefixField extends StatelessWidget {
  const _InrPrefixField({
    required this.controller,
    required this.hintText,
  });

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.colorBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.colorBgLayout,
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(AppSpacing.radiusSm - 1),
              ),
              border: Border(
                right: BorderSide(color: AppColors.colorBorder, width: 1),
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              'INR',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.colorTextSecondary,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.colorText,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GstTreatmentDropdown extends StatefulWidget {
  const _GstTreatmentDropdown({
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    required this.onAddNewTap,
  });

  final List<GstTreatmentOption> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;
  final VoidCallback onAddNewTap;

  @override
  State<_GstTreatmentDropdown> createState() => _GstTreatmentDropdownState();
}

class _GstTreatmentDropdownState extends State<_GstTreatmentDropdown> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isOpen = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _query = '';
        _searchCtrl.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.options.where((opt) {
      if (q.isEmpty) return true;
      return opt.title.toLowerCase().contains(q) ||
          opt.subtitle.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('gst_treatment_dropdown_trigger'),
          onTap: _toggle,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(
                color: _isOpen ? AppColors.brandGold : AppColors.colorBorder,
                width: _isOpen ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selectedValue,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.colorText,
                    ),
                  ),
                ),
                Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: AppColors.colorTextTertiary,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen) ...[
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.brandGoldBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1806452F),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                  child: TextField(
                    key: const Key('gst_treatment_search_input'),
                    controller: _searchCtrl,
                    onChanged: (val) => setState(() => _query = val),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.colorText,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 17,
                        color: AppColors.colorTextTertiary,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppColors.brandGoldBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: AppColors.brandGoldBorder),
                      ),
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Text(
                      'No matching GST treatment',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.colorTextSecondary,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 210),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final opt = filtered[index];
                        final isSelected = opt.title == widget.selectedValue;
                        return InkWell(
                          onTap: () {
                            setState(() => _isOpen = false);
                            widget.onSelected(opt.title);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.brandGoldSurface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opt.title,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: AppColors.colorTextHeading,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  opt.subtitle,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.colorTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const Divider(height: 1, color: AppColors.colorSplit),
                InkWell(
                  key: const Key('add_gst_treatment_trigger'),
                  onTap: () {
                    setState(() => _isOpen = false);
                    widget.onAddNewTap();
                  },
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 17,
                          color: AppColors.brandGoldDeep,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Add GST Treatment',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandGoldDeep,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AddGstTreatmentDialog extends StatefulWidget {
  const _AddGstTreatmentDialog({required this.existingTitles});

  final List<String> existingTitles;

  @override
  State<_AddGstTreatmentDialog> createState() => _AddGstTreatmentDialogState();
}

class _AddGstTreatmentDialogState extends State<_AddGstTreatmentDialog> {
  static const List<String> _presets = [
    'Overseas',
    'Special Economic Zone',
    'Deemed Export',
    'Government Entity',
  ];

  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _controller.text.trim();
    final availablePresets = _presets
        .where(
          (p) => !widget.existingTitles
              .any((e) => e.toLowerCase() == p.toLowerCase()),
        )
        .toList();

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Add GST Treatment',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.colorTextTertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('new_gst_treatment_input'),
                controller: _controller,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Pick one or type a new GST treatment',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppColors.brandGoldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppColors.brandGoldBorder),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                ),
              ),
              if (availablePresets.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: availablePresets
                      .map(
                        (preset) => ActionChip(
                          label: Text(
                            preset,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          backgroundColor: AppColors.brandGoldSurface,
                          side: const BorderSide(
                            color: AppColors.brandGoldBorder,
                          ),
                          onPressed: () {
                            _controller.text = preset;
                            setState(() {});
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 10),
              const Text(
                'It is added to the GST Treatment list for all customers.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.colorTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorText,
                      side: const BorderSide(color: AppColors.colorBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const Key('confirm_add_gst_treatment_btn'),
                    onPressed: trimmed.isEmpty
                        ? null
                        : () => Navigator.of(context).pop(trimmed),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandGold,
                      disabledBackgroundColor: AppColors.brandGoldSurface,
                      foregroundColor: AppColors.brandDarkForestGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w700),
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

class _CustomerNumberPrefResult {
  const _CustomerNumberPrefResult({
    required this.autoGenerate,
    required this.prefix,
  });

  final bool autoGenerate;
  final String prefix;
}

class _CustomerNumberPreferencesDialog extends StatefulWidget {
  const _CustomerNumberPreferencesDialog({
    required this.customerCount,
    required this.initialAutoGenerate,
    required this.initialPrefix,
    required this.previewBuilder,
  });

  final int customerCount;
  final bool initialAutoGenerate;
  final String initialPrefix;
  final String Function([String? prefix]) previewBuilder;

  @override
  State<_CustomerNumberPreferencesDialog> createState() =>
      _CustomerNumberPreferencesDialogState();
}

class _CustomerNumberPreferencesDialogState
    extends State<_CustomerNumberPreferencesDialog> {
  late bool _autoGenerate;
  late final TextEditingController _prefixController;

  @override
  void initState() {
    super.initState();
    _autoGenerate = widget.initialAutoGenerate;
    _prefixController = TextEditingController(text: widget.initialPrefix);
  }

  @override
  void dispose() {
    _prefixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.previewBuilder(_prefixController.text);

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Configure Customer Number Preferences',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.colorTextTertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandGoldSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.brandGoldBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_rounded,
                      size: 18,
                      color: AppColors.brandGoldDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You have ${widget.customerCount} ${widget.customerCount == 1 ? 'customer' : 'customers'}. Changes apply to new customers only.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.colorTextBody,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Auto-generate customer numbers',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                key: const Key('auto_generate_customer_num_switch'),
                onTap: () => setState(() => _autoGenerate = !_autoGenerate),
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 82,
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _autoGenerate
                        ? AppColors.brandGoldDeep
                        : AppColors.colorBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisAlignment: _autoGenerate
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.start,
                    children: [
                      if (_autoGenerate)
                        const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Text(
                            'Auto',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Each new customer gets the next number automatically',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.colorTextSecondary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Prefix',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 190,
                child: TextField(
                  key: const Key('customer_number_prefix_input'),
                  controller: _prefixController,
                  enabled: _autoGenerate,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'CUS-',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _autoGenerate
                    ? 'Next number: $preview'
                    : 'Manual entry enabled for new customers',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.colorTextSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorText,
                      side: const BorderSide(color: AppColors.colorBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const Key('save_customer_number_pref_btn'),
                    onPressed: () => Navigator.of(context).pop(
                      _CustomerNumberPrefResult(
                        autoGenerate: _autoGenerate,
                        prefix: _prefixController.text.trim(),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandGold,
                      foregroundColor: AppColors.brandDarkForestGreen,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(fontWeight: FontWeight.w700),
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

class _GstPrefillDialog extends StatefulWidget {
  const _GstPrefillDialog({
    required this.initialGstin,
    this.suggestions = const [],
  });

  final String initialGstin;
  final List<String> suggestions;

  @override
  State<_GstPrefillDialog> createState() => _GstPrefillDialogState();
}

class _GstPrefillDialogState extends State<_GstPrefillDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialGstin);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canFetch = _controller.text.trim().length >= 15;

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Prefill Customer Details From the GST Portal',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.colorTextTertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  RichText(
                    text: const TextSpan(
                      text: 'GSTIN/UIN',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.colorError,
                      ),
                      children: [
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: AppColors.colorError),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('gst_prefill_input'),
                      controller: _controller,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 15,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        counterText: '',
                        isDense: true,
                        hintText: 'Select or type the GSTIN',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.brandGoldBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.brandGoldBorder,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const Key('gst_prefill_fetch_btn'),
                    onPressed: canFetch
                        ? () => Navigator.of(context)
                            .pop(_controller.text.trim().toUpperCase())
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandGold,
                      disabledBackgroundColor: AppColors.brandGoldSurface,
                      foregroundColor: AppColors.brandDarkForestGreen,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Fetch',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              if (widget.suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.suggestions
                      .take(3)
                      .map(
                        (gst) => ActionChip(
                          label: Text(
                            gst,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: AppColors.brandGoldSurface,
                          side: const BorderSide(
                            color: AppColors.brandGoldBorder,
                          ),
                          onPressed: () {
                            _controller.text = gst;
                            setState(() {});
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 10),
              const Text(
                'The name, GSTIN, PAN, state and billing address are filled in. You can edit them before saving.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.colorTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
