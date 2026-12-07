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

/// Merchant or retail customer managed by the sales representative.
class CustomerModel {
  const CustomerModel({
    required this.id,
    this.customerCode = 'CUS-00001',
    required this.shopName,
    this.contactName = '',
    required this.phone,
    this.city = '',
    this.address = '',
    this.pinCode = '',
    this.beat = 'TARAMANI -1',
    this.tier = CustomerTier.tier1,
    this.hasTier = true,
    this.gstTreatment = 'Unregistered Business',
    this.gstin = '',
    this.creditLimit = 50000,
    required this.createdAt,
  });

  final String id;
  final String customerCode;
  final String shopName;
  final String contactName;
  final String phone;
  final String city;
  final String address;
  final String pinCode;
  final String beat;
  final CustomerTier tier;
  final bool hasTier;
  final String gstTreatment;
  final String gstin;
  final double creditLimit;
  final DateTime createdAt;

  String get initial {
    final trimmed = shopName.trim();
    if (trimmed.isEmpty) return 'C';
    return trimmed[0].toUpperCase();
  }
}
