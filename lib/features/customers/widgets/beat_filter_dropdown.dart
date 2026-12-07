import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';

/// Searchable Beat filter dropdown matching the Ant Design inline Select
/// pattern (`All beats (N)` + all beats with live counts).
class BeatFilterDropdown extends StatefulWidget {
  const BeatFilterDropdown({
    super.key,
    required this.beats,
    required this.beatCounts,
    required this.totalCount,
    required this.selectedBeat,
    required this.onBeatSelected,
  });

  final List<String> beats;
  final Map<String, int> beatCounts;
  final int totalCount;
  final String? selectedBeat;
  final ValueChanged<String?> onBeatSelected;

  @override
  State<BeatFilterDropdown> createState() => _BeatFilterDropdownState();
}

class _BeatFilterDropdownState extends State<BeatFilterDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isOpen = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggle() {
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

  void _select(String? beat) {
    setState(() {
      _isOpen = false;
      _query = '';
      _searchController.clear();
      _searchFocusNode.unfocus();
    });
    widget.onBeatSelected(beat);
  }

  String _displayLabel(String? beat) {
    if (beat == null) return 'All beats (${widget.totalCount})';
    final count = widget.beatCounts[beat] ?? 0;
    return '$beat ($count)';
  }

  @override
  Widget build(BuildContext context) {
    final sortedBeats = [...widget.beats]..sort();
    final q = _query.trim().toLowerCase();
    final showAllOption = q.isEmpty || 'all beats'.contains(q);
    final filteredBeats = sortedBeats
        .where((b) => q.isEmpty || b.toLowerCase().contains(q))
        .toList();
    final activeLabel = _displayLabel(widget.selectedBeat);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          key: const Key('customers_beat_dropdown_trigger'),
          onTap: _toggle,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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
                        blurRadius: 5,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: _isOpen
                      ? AppColors.brandGoldDeep
                      : AppColors.brandGoldDeep,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _isOpen
                      ? TextField(
                          key: const Key('customers_beat_search_input'),
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (val) => setState(() => _query = val),
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.colorText,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            hintText: activeLabel,
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.colorTextSecondary,
                            ),
                          ),
                        )
                      : Text(
                          activeLabel,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.colorText,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isOpen
                      ? Icons.search_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: _isOpen ? 18 : 20,
                  color: AppColors.colorTextTertiary,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen)
          Container(
            key: const Key('customers_beat_dropdown_menu'),
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.colorBorderSecondary),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18043B29),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: (!showAllOption && filteredBeats.isEmpty)
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Text(
                      'No matching beats',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.colorTextTertiary,
                      ),
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    children: [
                      if (showAllOption)
                        _BeatOptionTile(
                          label: _displayLabel(null),
                          isSelected: widget.selectedBeat == null,
                          onTap: () => _select(null),
                        ),
                      for (final beat in filteredBeats)
                        _BeatOptionTile(
                          label: _displayLabel(beat),
                          isSelected: widget.selectedBeat == beat,
                          onTap: () => _select(beat),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _BeatOptionTile extends StatelessWidget {
  const _BeatOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandGoldSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.colorText,
          ),
        ),
      ),
    );
  }
}
    