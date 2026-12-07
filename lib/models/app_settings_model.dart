import 'customer_model.dart';

/// User-configurable preferences, Order Buffer rules, and per-tier
/// minimum product pricing limits (all active by default).
class AppSettingsModel {
  static const Map<CustomerTier, Map<String, double>>
      defaultTierLowestPriceLimits = {
    CustomerTier.tier1: {'prod-borbon': 180.00},
    CustomerTier.tier2: {'prod-borbon': 188.00},
    CustomerTier.tier3: {'prod-borbon': 195.00},
  };

  const AppSettingsModel({
    this.enableOrderAlerts = true,
    this.showSkuCodes = true,
    this.confirmBeforeOrder = true,
    this.autoResetDateOnLaunch = false,
    this.enableMaxOutstandingInvoice = true,
    this.maxOutstandingInvoice = 1,
    this.enableMaxOutstandingBalance = true,
    this.maxOutstandingBalance = 100.0,
    this.tierLowestPriceLimits = defaultTierLowestPriceLimits,
  });

  final bool enableOrderAlerts;
  final bool showSkuCodes;
  final bool confirmBeforeOrder;
  final bool autoResetDateOnLaunch;
  final bool enableMaxOutstandingInvoice;
  final int? maxOutstandingInvoice;
  final bool enableMaxOutstandingBalance;
  final double? maxOutstandingBalance;

  /// Optional per-tier (`Tier 1`, `Tier 2`, `Tier 3`) minimum allowed selling
  /// price overrides keyed by `productId`.
  final Map<CustomerTier, Map<String, double>> tierLowestPriceLimits;

  AppSettingsModel copyWith({
    bool? enableOrderAlerts,
    bool? showSkuCodes,
    bool? confirmBeforeOrder,
    bool? autoResetDateOnLaunch,
    bool? enableMaxOutstandingInvoice,
    int? maxOutstandingInvoice,
    bool? enableMaxOutstandingBalance,
    double? maxOutstandingBalance,
    Map<CustomerTier, Map<String, double>>? tierLowestPriceLimits,
  }) {
    return AppSettingsModel(
      enableOrderAlerts: enableOrderAlerts ?? this.enableOrderAlerts,
      showSkuCodes: showSkuCodes ?? this.showSkuCodes,
      confirmBeforeOrder: confirmBeforeOrder ?? this.confirmBeforeOrder,
      autoResetDateOnLaunch:
          autoResetDateOnLaunch ?? this.autoResetDateOnLaunch,
      enableMaxOutstandingInvoice:
          enableMaxOutstandingInvoice ?? this.enableMaxOutstandingInvoice,
      maxOutstandingInvoice:
          maxOutstandingInvoice ?? this.maxOutstandingInvoice,
      enableMaxOutstandingBalance:
          enableMaxOutstandingBalance ?? this.enableMaxOutstandingBalance,
      maxOutstandingBalance:
          maxOutstandingBalance ?? this.maxOutstandingBalance,
      tierLowestPriceLimits:
          tierLowestPriceLimits ?? this.tierLowestPriceLimits,
    );
  }
}
