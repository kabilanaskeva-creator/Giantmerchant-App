import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';

/// Ant Design `RangePicker` pill displaying `dd/MM/yy → dd/MM/yy` with calendar icon.
class AntDateRangePicker extends StatelessWidget {
  const AntDateRangePicker({
    super.key,
    required this.range,
    required this.onTap,
  });

  final DateTimeRange range;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final startText = AppFormatters.formatCompactDate(range.start);
    final endText = AppFormatters.formatCompactDate(range.end);

    return Material(
      color: AppColors.colorBgContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: AppColors.colorBorder, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                startText,
                style: const TextStyle(
                  color: AppColors.colorTextBody,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: AppColors.colorTextTertiary,
                ),
              ),
              Text(
                endText,
                style: const TextStyle(
                  color: AppColors.colorTextBody,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.colorTextQuaternary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
