import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/customer_model.dart';
import '../../../shared/components/ant_tag.dart';

/// Ant Design searchable Customer dropdown displaying `Shop Name (BEAT)` and
/// semantic `Tier 1` / `Tier 2` / `Tier 3` badges grouped under "Assigned to me".
class CustomerTierDropdown extends StatefulWidget {
  const CustomerTierDropdown({
    super.key,
    required this.beat,
    required this.customers,
    required this.selectedCustomer,
    required this.onCustomerSelected,
  });

  final String beat;
  final List<CustomerModel> customers;
  final CustomerModel? selectedCustomer;
  final ValueChanged<CustomerModel> onCustomerSelected;

  @override
  State<CustomerTierDropdown> createState() => _CustomerTierDropdownState();
}

class _CustomerTierDropdownState extends State<CustomerTierDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isOpen = false;
  String _query = '';

  @override
  void didUpdateWidget(covariant CustomerTierDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.beat != widget.beat) {
      _isOpen = false;
      _query = '';
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _query = '';
        _searchController.clear();
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
      }
    });
  }

  void _pickCustomer(CustomerModel customer) {
    setState(() {
      _isOpen = false;
      _query = '';
      _searchController.clear();
      _searchFocusNode.unfocus();
    });
    widget.onCustomerSelected(customer);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selectedCustomer;
    final filtered = widget.customers.where((c) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return c.shopName.toLowerCase().contains(q) ||
          c.beat.toLowerCase().contains(q) ||
          c.tier.label.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _toggleDropdown,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(
                color: _isOpen ? AppColors.brandGold : AppColors.colorBorder,
                width: _isOpen ? 1.5 : 1,
              ),
              boxShadow: _isOpen
                  ? const [
                      BoxShadow(
                        color: Color(0x26E9C66D),
                        blurRadius: 4,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _isOpen
                      ? Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            if (_query.isEmpty && selected != null)
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${selected.shopName} (${selected.beat})',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.colorTextQuaternary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AntTag(
                                    label: selected.tier.label,
                                    tone: AntTag.toneForTier(selected.tier),
                                  ),
                                ],
                              ),
                            TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              onChanged: (val) =>
                                  setState(() => _query = val.trim()),
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.colorText,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                hintText: selected == null
                                    ? 'Select customer in ${widget.beat}'
                                    : null,
                                hintStyle: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.colorTextQuaternary,
                                ),
                              ),
                            ),
                          ],
                        )
                      : selected != null
                          ? Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${selected.shopName} (${selected.beat})',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.colorText,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AntTag(
                                  label: selected.tier.label,
                                  tone: AntTag.toneForTier(selected.tier),
                                ),
                              ],
                            )
                          : Text(
                              'Select customer in ${widget.beat}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.colorTextQuaternary,
                              ),
                            ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isOpen
                      ? Icons.search_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: _isOpen ? 19 : 22,
                  color: _isOpen
                      ? AppColors.colorTextTertiary
                      : AppColors.colorTextQuaternary,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen)
          Container(
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 240),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.colorBorderSecondary),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Text(
                    'Assigned to me',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.colorTextTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    child: Text(
                      'No matching customers in this beat',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.colorTextTertiary,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(bottom: 6),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final customer = filtered[index];
                        final isSelected = selected?.id == customer.id;
                        return InkWell(
                          onTap: () => _pickCustomer(customer),
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.brandGoldSurface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${customer.shopName} (${customer.beat})',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: AppColors.colorText,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AntTag(
                                  label: customer.tier.label,
                                  tone: AntTag.toneForTier(customer.tier),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
