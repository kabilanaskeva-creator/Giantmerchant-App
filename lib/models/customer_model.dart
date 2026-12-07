/// Pricing tier assigned to a wholesale/retail customer.
enum CustomerTier { tier1, tier2, tier3 }

extension CustomerTierInfo on CustomerTier {
  String get label {
    switch (this) {
      case CustomerTier.tier1:
        return 'Tier 1';
      case CustomerTier.tier2:
        return 'Tier 2';
      case CustomerTier.tier3:
        return 'Tier 3';
    }
  }

  String get pricingNotice {
    switch (this) {
      case CustomerTier.tier1:
        return 'Tier 1 customer – Tier 1 lowest prices apply';
      case CustomerTier.tier2:
        return 'Tier 2 customer – Tier 2 wholesale prices apply';
      case CustomerTier.tier3:
        return 'Tier 3 customer – Tier 3 standard prices apply';
    }
  }
}

/// Additional contact person entry attached to a customer account.
class CustomerContactPerson {
  const CustomerContactPerson({
    this.salutation = 'Mr.',
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.workPhone = '',
    this.mobile = '',
  });

  final String salutation;
  final String firstName;
  final String lastName;
  final String email;
  final String workPhone;
  final String mobile;

  String get fullName => [salutation, firstName, lastName]
      .where((p) => p.trim().isNotEmpty)
      .map((p) => p.trim())
      .join(' ');
}

/// Merchant or retail customer managed by the sales representative.
class CustomerModel {
  const CustomerModel({
    required this.id,
    this.customerCode = 'CUS-00001',
    required this.shopName,
    this.contactName = '',
    required this.phone,
    this.workPhone = '',
    this.city = '',
    this.state = '',
    this.address = '',
    this.pinCode = '',
    this.beat = 'TARAMANI -1',
    this.tier = CustomerTier.tier1,
    this.hasTier = true,
    this.isAssigned = true,
    this.customerType = 'Business',
    this.salutation = '',
    this.firstName = '',
    this.lastName = '',
    this.companyName = '',
    this.gstTreatment = 'Unregistered Business',
    this.gstin = '',
    this.businessLegalName = '',
    this.pan = '',
    this.taxPreference = 'Taxable',
    this.currency = 'INR - Indian Rupee',
    this.accountsReceivable = 'Accounts Receivable',
    this.openingBalance = 0,
    this.creditLimit = 50000,
    this.paymentTerms = 'Due on Receipt',
    this.payWithin = 'Same day (on receipt)',
    this.billingAttention = '',
    this.billingCountry = 'India',
    this.billingStreet2 = '',
    this.billingPhone = '',
    this.billingFax = '',
    this.shippingSameAsBilling = false,
    this.shippingAttention = '',
    this.shippingCountry = 'India',
    this.shippingAddress = '',
    this.shippingStreet2 = '',
    this.shippingCity = '',
    this.shippingState = '',
    this.shippingPinCode = '',
    this.shippingPhone = '',
    this.shippingFax = '',
    this.shippingMapLocation = '',
    this.remarks = '',
    this.locationPin = '',
    this.contactPersons = const [],
    this.documentNames = const [],
    required this.createdAt,
  });

  final String id;
  final String customerCode;
  final String shopName;
  final String contactName;
  final String phone;
  final String workPhone;
  final String city;
  final String state;
  final String address;
  final String pinCode;
  final String beat;
  final CustomerTier tier;
  final bool hasTier;
  final bool isAssigned;
  final String customerType;
  final String salutation;
  final String firstName;
  final String lastName;
  final String companyName;
  final String gstTreatment;
  final String gstin;
  final String businessLegalName;
  final String pan;
  final String taxPreference;
  final String currency;
  final String accountsReceivable;
  final double openingBalance;
  final double creditLimit;
  final String paymentTerms;
  final String payWithin;
  final String billingAttention;
  final String billingCountry;
  final String billingStreet2;
  final String billingPhone;
  final String billingFax;
  final bool shippingSameAsBilling;
  final String shippingAttention;
  final String shippingCountry;
  final String shippingAddress;
  final String shippingStreet2;
  final String shippingCity;
  final String shippingState;
  final String shippingPinCode;
  final String shippingPhone;
  final String shippingFax;
  final String shippingMapLocation;
  final String remarks;
  final String locationPin;
  final List<CustomerContactPerson> contactPersons;
  final List<String> documentNames;
  final DateTime createdAt;

  String get initial {
    final trimmed = shopName.trim();
    if (trimmed.isEmpty) return 'C';
    return trimmed[0].toUpperCase();
  }

  String get twoLetterInitials {
    final parts = shopName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return initial;
  }

  CustomerModel copyWith({
    String? customerCode,
    String? shopName,
    String? contactName,
    String? phone,
    String? workPhone,
    String? city,
    String? state,
    String? address,
    String? pinCode,
    String? beat,
    CustomerTier? tier,
    bool? hasTier,
    bool? isAssigned,
    String? customerType,
    String? salutation,
    String? firstName,
    String? lastName,
    String? companyName,
    String? gstTreatment,
    String? gstin,
    String? businessLegalName,
    String? pan,
    String? taxPreference,
    String? currency,
    String? accountsReceivable,
    double? openingBalance,
    double? creditLimit,
    String? paymentTerms,
    String? payWithin,
    String? billingAttention,
    String? billingCountry,
    String? billingStreet2,
    String? billingPhone,
    String? billingFax,
    bool? shippingSameAsBilling,
    String? shippingAttention,
    String? shippingCountry,
    String? shippingAddress,
    String? shippingStreet2,
    String? shippingCity,
    String? shippingState,
    String? shippingPinCode,
    String? shippingPhone,
    String? shippingFax,
    String? shippingMapLocation,
    String? remarks,
    String? locationPin,
    List<CustomerContactPerson>? contactPersons,
    List<String>? documentNames,
  }) {
    return CustomerModel(
      id: id,
      customerCode: customerCode ?? this.customerCode,
      shopName: shopName ?? this.shopName,
      contactName: contactName ?? this.contactName,
      phone: phone ?? this.phone,
      workPhone: workPhone ?? this.workPhone,
      city: city ?? this.city,
      state: state ?? this.state,
      address: address ?? this.address,
      pinCode: pinCode ?? this.pinCode,
      beat: beat ?? this.beat,
      tier: tier ?? this.tier,
      hasTier: hasTier ?? this.hasTier,
      isAssigned: isAssigned ?? this.isAssigned,
      customerType: customerType ?? this.customerType,
      salutation: salutation ?? this.salutation,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      companyName: companyName ?? this.companyName,
      gstTreatment: gstTreatment ?? this.gstTreatment,
      gstin: gstin ?? this.gstin,
      businessLegalName: businessLegalName ?? this.businessLegalName,
      pan: pan ?? this.pan,
      taxPreference: taxPreference ?? this.taxPreference,
      currency: currency ?? this.currency,
      accountsReceivable: accountsReceivable ?? this.accountsReceivable,
      openingBalance: openingBalance ?? this.openingBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      payWithin: payWithin ?? this.payWithin,
      billingAttention: billingAttention ?? this.billingAttention,
      billingCountry: billingCountry ?? this.billingCountry,
      billingStreet2: billingStreet2 ?? this.billingStreet2,
      billingPhone: billingPhone ?? this.billingPhone,
      billingFax: billingFax ?? this.billingFax,
      shippingSameAsBilling:
          shippingSameAsBilling ?? this.shippingSameAsBilling,
      shippingAttention: shippingAttention ?? this.shippingAttention,
      shippingCountry: shippingCountry ?? this.shippingCountry,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      shippingStreet2: shippingStreet2 ?? this.shippingStreet2,
      shippingCity: shippingCity ?? this.shippingCity,
      shippingState: shippingState ?? this.shippingState,
      shippingPinCode: shippingPinCode ?? this.shippingPinCode,
      shippingPhone: shippingPhone ?? this.shippingPhone,
      shippingFax: shippingFax ?? this.shippingFax,
      shippingMapLocation: shippingMapLocation ?? this.shippingMapLocation,
      remarks: remarks ?? this.remarks,
      locationPin: locationPin ?? this.locationPin,
      contactPersons: contactPersons ?? this.contactPersons,
      documentNames: documentNames ?? this.documentNames,
      createdAt: createdAt,
    );
  }
}
