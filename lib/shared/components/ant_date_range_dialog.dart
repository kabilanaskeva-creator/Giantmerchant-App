import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';

/// Compact Ant Design date range picker dialog replacing the full-screen
/// Material `showDateRangePicker`.
class AntDateRangeDialog extends StatefulWidget {
  const AntDateRangeDialog({
    super.key,
    required this.initialRange,
    required this.firstDate,
    required this.lastDate,
    this.today,
  });

  final DateTimeRange initialRange;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? today;

  /// Opens the compact date range picker dialog and returns the chosen range,
  /// or `null` if dismissed.
  static Future<DateTimeRange?> show(
    BuildContext context, {
    required DateTimeRange initialRange,
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? today,
  }) {
    return showDialog<DateTimeRange>(
      context: context,
      builder: (_) => AntDateRangeDialog(
        initialRange: initialRange,
        firstDate: firstDate,
        lastDate: lastDate,
        today: today,
      ),
    );
  }

  @override
  State<AntDateRangeDialog> createState() => _AntDateRangeDialogState();
}

class _AntDateRangeDialogState extends State<AntDateRangeDialog> {
  static const List<String> _weekdayHeaders = [
    'S',
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
  ];

  late DateTime _firstDate;
  late DateTime _lastDate;
  late DateTime _today;
  late DateTime _visibleMonth;
  late DateTime _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _firstDate = AppFormatters.dateOnly(widget.firstDate);
    _lastDate = AppFormatters.dateOnly(widget.lastDate);
    _today = AppFormatters.dateOnly(widget.today ?? DateTime.now());
    _startDate = _clampDate(AppFormatters.dateOnly(widget.initialRange.start));
    _endDate = _clampDate(AppFormatters.dateOnly(widget.initialRange.end));
    if (_endDate!.isBefore(_startDate)) {
      final tmp = _startDate;
      _startDate = _endDate!;
      _endDate = tmp;
    }
    _visibleMonth = DateTime(_endDate!.year, _endDate!.month, 1);
  }

  DateTime _clampDate(DateTime date) {
    if (date.isBefore(_firstDate)) return _firstDate;
    if (date.isAfter(_lastDate)) return _lastDate;
    return date;
  }

  bool get _canGoPrevMonth {
    final prevMonthEnd = DateTime(_visibleMonth.year, _visibleMonth.month, 0);
    return !prevMonthEnd.isBefore(_firstDate);
  }

  bool get _canGoNextMonth {
    final nextMonthStart = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      1,
    );
    return !nextMonthStart.isAfter(_lastDate);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + delta,
        1,
      );
    });
  }

  void _applyPreset(DateTime start, DateTime end) {
    final clampedStart = _clampDate(AppFormatters.dateOnly(start));
    final clampedEnd = _clampDate(AppFormatters.dateOnly(end));
    setState(() {
      _startDate = clampedStart;
      _endDate = clampedEnd;
      _visibleMonth = DateTime(clampedEnd.year, clampedEnd.month, 1);
    });
  }

  void _onDayTap(DateTime day) {
    setState(() {
      if (_endDate != null) {
        _startDate = day;
        _endDate = null;
      } else if (day.isBefore(_startDate)) {
        _endDate = _startDate;
        _startDate = day;
      } else {
        _endDate = day;
      }
    });
  }

  bool _matchesRange(DateTime aStart, DateTime aEnd) {
    final effectiveEnd = _endDate ?? _startDate;
    return AppFormatters.isSameDay(_startDate, _clampDate(aStart)) &&
        AppFormatters.isSameDay(effectiveEnd, _clampDate(aEnd));
  }

  void _submit() {
    final effectiveEnd = _endDate ?? _startDate;
    Navigator.of(context).pop(
      DateTimeRange(start: _startDate, end: effectiveEnd),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveEnd = _endDate ?? _startDate;
    final startLabel = AppFormatters.formatCompactDate(_startDate);
    final endLabel = _endDate == null
        ? 'Pick end'
        : AppFormatters.formatCompactDate(effectiveEnd);

    final last7Start = _today.subtract(const Duration(days: 6));
    final thisMonthStart = DateTime(_today.year, _today.month, 1);
    final lastMonthEnd = DateTime(_today.year, _today.month, 0);
    final lastMonthStart = DateTime(lastMonthEnd.year, lastMonthEnd.month, 1);

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Date Range',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.colorTextSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandForestSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$startLabel → $endLabel',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandForestGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _PresetChip(
                    label: 'Today',
                    selected: _matchesRange(_today, _today),
                    onTap: () => _applyPreset(_today, _today),
                  ),
                  _PresetChip(
                    label: 'Last 7d',
                    selected: _matchesRange(last7Start, _today),
                    onTap: () => _applyPreset(last7Start, _today),
                  ),
                  _PresetChip(
                    label: 'This Month',
                    selected: _matchesRange(thisMonthStart, _today),
                    onTap: () => _applyPreset(thisMonthStart, _today),
                  ),
                  _PresetChip(
                    label: 'Last Month',
                    selected: _matchesRange(lastMonthStart, lastMonthEnd),
                    onTap: () => _applyPreset(lastMonthStart, lastMonthEnd),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                decoration: BoxDecoration(
                  color: AppColors.colorBgLayout,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.colorSplit),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        _MonthNavButton(
                          icon: Icons.chevron_left_rounded,
                          enabled: _canGoPrevMonth,
                          onTap: () => _changeMonth(-1),
                        ),
                        Expanded(
                          child: Text(
                            AppFormatters.formatMonthYear(_visibleMonth),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.colorTextHeading,
                            ),
                          ),
                        ),
                        _MonthNavButton(
                          icon: Icons.chevron_right_rounded,
                          enabled: _canGoNextMonth,
                          onTap: () => _changeMonth(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: _weekdayHeaders
                          .map(
                            (label) => Expanded(
                              child: Center(
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.colorTextSecondary,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 4),
                    _buildMonthGrid(),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.colorTextBody,
                      side: const BorderSide(color: AppColors.colorBorder),
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandForestGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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

  Widget _buildMonthGrid() {
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    // Sunday = 0 .. Saturday = 6
    final leadingEmpty = _visibleMonth.weekday % 7;
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final rows = <Widget>[];
    for (int row = 0; row < rowCount; row++) {
      final cells = <Widget>[];
      for (int col = 0; col < 7; col++) {
        final index = row * 7 + col;
        final dayNumber = index - leadingEmpty + 1;
        if (dayNumber < 1 || dayNumber > daysInMonth) {
          cells.add(const Expanded(child: SizedBox(height: 30)));
        } else {
          final date =
              DateTime(_visibleMonth.year, _visibleMonth.month, dayNumber);
          cells.add(Expanded(child: _buildDayCell(date)));
        }
      }
      rows.add(Row(children: cells));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }

  Widget _buildDayCell(DateTime day) {
    final isEnabled = !day.isBefore(_firstDate) && !day.isAfter(_lastDate);
    final isStart = AppFormatters.isSameDay(day, _startDate);
    final isEnd = _endDate != null && AppFormatters.isSameDay(day, _endDate!);
    final isSelectedEndpoint = isStart || isEnd;
    final hasSpan = _endDate != null && !AppFormatters.isSameDay(_startDate, _endDate!);
    final isInRange = hasSpan && day.isAfter(_startDate) && day.isBefore(_endDate!);
    final isToday = AppFormatters.isSameDay(day, _today);

    Color? bandColor;
    BorderRadius? bandRadius;
    if (hasSpan) {
      if (isStart) {
        bandColor = AppColors.brandForestSurface;
        bandRadius = const BorderRadius.horizontal(left: Radius.circular(16));
      } else if (isEnd) {
        bandColor = AppColors.brandForestSurface;
        bandRadius = const BorderRadius.horizontal(right: Radius.circular(16));
      } else if (isInRange) {
        bandColor = AppColors.brandForestSurface;
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isEnabled ? () => _onDayTap(day) : null,
      child: Container(
        height: 30,
        alignment: Alignment.center,
        decoration: bandColor != null
            ? BoxDecoration(color: bandColor, borderRadius: bandRadius)
            : null,
        child: Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelectedEndpoint ? AppColors.brandForestGreen : null,
            shape: BoxShape.circle,
            border: !isSelectedEndpoint && isToday
                ? Border.all(color: AppColors.brandForestBorder, width: 1)
                : null,
          ),
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelectedEndpoint
                  ? FontWeight.w600
                  : isInRange || isToday
                      ? FontWeight.w600
                      : FontWeight.w400,
              color: !isEnabled
                  ? AppColors.colorTextQuaternary
                  : isSelectedEndpoint
                      ? Colors.white
                      : isInRange || isToday
                          ? AppColors.brandForestGreen
                          : AppColors.colorTextBody,
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandForestSurface
              : AppColors.colorBgLayout,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.brandForestBorder
                : AppColors.colorBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? AppColors.brandForestGreen
                : AppColors.colorTextBody,
          ),
        ),
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? AppColors.colorTextBody
              : AppColors.colorTextQuaternary,
        ),
      ),
    );
  }
}
