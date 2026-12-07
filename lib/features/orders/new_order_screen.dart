import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../models/customer_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../customers/add_customer_screen.dart';
import 'take_order_screen.dart';
import 'widgets/category_grid.dart';
import 'widgets/customer_tier_dropdown.dart';

/// New Sales Order (Step 1):
/// Select Beat & searchable Customer (showing Tier 1, 2, 3 badges, Tier pricing
/// notice, and Order limit exceeded alert), then tap `Take Order` to open
/// [TakeOrderScreen] with the split-pane category & product catalog.
class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({
    super.key,
    this.initialCustomer,
    this.initialQuantities,
    this.initialCustomRates,
  });

  final CustomerModel? initialCustomer;
  final Map<String, int>? initialQuantities;
  final Map<String, double>? initialCustomRates;

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final _beatFieldKey = GlobalKey<FormFieldState<String>>();
  String? _selectedBeat;
  CustomerModel? _selectedCustomer;
  String? _selectedCategory;

  bool get _customerPreselected => widget.initialCustomer != null;

  @override
  void initState() {
    super.initState();
    if (widget.initialCustomer != null) {
      _selectedBeat = widget.initialCustomer!.beat;
      _selectedCustomer = widget.initialCustomer;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final beats = SalesScope.of(context).beats;
    if (_selectedBeat == null && beats.isNotEmpty) {
      _selectedBeat = beats.first;
    }
  }

  Future<void> _openAddCustomer(String activeBeat) async {
    final created = await Navigator.of(context).push<CustomerModel>(
      MaterialPageRoute<CustomerModel>(
        builder: (_) => AddCustomerScreen(initialBeat: activeBeat),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _selectedBeat = created.beat;
        _selectedCustomer = created;
      });
    }
  }

  void _openTakeOrder(
    CustomerModel? effectiveCustomer,
    String activeBeat,
  ) {
    if (effectiveCustomer == null) {
      AppFeedback.showMessage(
        context,
        'Please select a customer in $activeBeat first.',
        isError: true,
      );
      return;
    }
    if (!effectiveCustomer.hasTier) {
      AppFeedback.showMessage(
        context,
        'This customer is not in any tier – ask the office to add them.',
        isError: true,
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TakeOrderScreen(
          customer: effectiveCustomer,
          initialCategory: _selectedCategory,
          initialQuantities: widget.initialQuantities,
          initialCustomRates: widget.initialCustomRates,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final beats = service.beats;
    final activeBeat =
        (_selectedBeat != null && beats.contains(_selectedBeat))
            ? _selectedBeat!
            : (beats.isNotEmpty ? beats.first : 'TARAMANI -1');
    final beatCustomers = service.customersInBeat(activeBeat);

    final effectiveCustomer =
        (_selectedCustomer != null && beatCustomers.contains(_selectedCustomer))
            ? _selectedCustomer
            : null;

    final bufferDetail = effectiveCustomer == null
        ? null
        : service.checkOrderBufferDetail(effectiveCustomer, 0.0);

    final categories = <String>[];
    for (final p in service.products) {
      if (!categories.contains(p.category)) {
        categories.add(p.category);
      }
    }

    final canTakeOrder =
        effectiveCustomer != null && _selectedCategory != null;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'New Sales Order',
        showLogo: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_customerPreselected) ...[
              const Text(
                'Beat',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              DropdownButtonFormField<String>(
                key: _beatFieldKey,
                initialValue: activeBeat,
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
                items: beats.map((beat) {
                  final count = service.customersInBeat(beat).length;
                  return DropdownMenuItem<String>(
                    value: beat,
                    child: Text(
                      '$beat ($count)',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.colorText,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedBeat = value;
                    _selectedCustomer = null;
                  });
                },
              ),
              const SizedBox(height: 18),
              const Text(
                'Customer',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              CustomerTierDropdown(
                beat: activeBeat,
                customers: beatCustomers,
                selectedCustomer: effectiveCustomer,
                onCustomerSelected: (customer) {
                  setState(() {
                    _selectedCustomer = customer;
                  });
                },
              ),
            ],
            if (effectiveCustomer != null) ...[
              if (!effectiveCustomer.hasTier) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.colorErrorBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.colorErrorBorder),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.colorError,
                        size: 19,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Orders cannot be taken yet',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorError,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'This customer is not in any tier – ask the office to add them.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.colorError,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (bufferDetail != null && bufferDetail.isExceeded) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('new_order_limit_exceeded_banner'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.colorErrorBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.colorErrorBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.cancel_rounded,
                        color: AppColors.colorError,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order limit exceeded',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorError,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              bufferDetail.summaryWithHint,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.35,
                                color: AppColors.colorError,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (!_customerPreselected) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    AntTag(
                      label: effectiveCustomer.hasTier
                          ? effectiveCustomer.tier.label
                          : 'No tier',
                      tone: effectiveCustomer.hasTier
                          ? AntTag.toneForTier(effectiveCustomer.tier)
                          : AntTagTone.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        effectiveCustomer.hasTier
                            ? effectiveCustomer.tier.pricingNotice
                            : 'No tier assigned',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            if (!_customerPreselected) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _openAddCustomer(activeBeat),
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    '+ Add new customer',
                    style: TextStyle(
                      color: AppColors.brandForestGreen,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SearchableCategorySection(
              title: 'Shop by category',
              categories: categories,
              selectedCategory: _selectedCategory,
              onCategoryTap: (cat) => setState(() => _selectedCategory = cat),
            ),
            if (canTakeOrder) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('take_order_btn'),
                  onPressed: () =>
                      _openTakeOrder(effectiveCustomer, activeBeat),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandForestGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 19,
                        color: AppColors.brandGoldLight,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Take Order',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
