import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/employee_model.dart';

/// Dark obsidian hero card displaying dynamic time greeting, employee name
/// in gold, formatted date, and circular gold initial avatar.
class GreetingHeroCard extends StatelessWidget {
  const GreetingHeroCard({
    super.key,
    required this.employee,
    required this.currentDate,
    this.onAvatarTap,
  });

  final EmployeeModel employee;
  final DateTime currentDate;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final greeting = AppFormatters.getGreeting(currentDate);
    final dateText = AppFormatters.formatFullDate(currentDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.heroDarkBg,
            AppColors.heroDarkGradientEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(
                    color: AppColors.colorTextOnDarkMuted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  employee.name,
                  style: const TextStyle(
                    color: AppColors.brandGoldLight,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dateText,
                  style: const TextStyle(
                    color: AppColors.colorTextOnDarkSubtle,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: AppColors.brandGoldLight,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onAvatarTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Text(
                  employee.initial,
                  style: const TextStyle(
                    color: AppColors.brandBlack,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
