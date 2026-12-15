import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_button.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_logo.dart';
import '../settings/settings_screen.dart';

/// Displays the Giant Merchants brand seal and sales employee profile details.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.embedded = false,
  });

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final emp = service.currentEmployee;

    final bodyContent = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.heroDarkBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: AppColors.brandGold, width: 1),
            ),
            child: Column(
              children: [
                const GiantMerchantsLogo(size: 96),
                const SizedBox(height: 12),
                const Text(
                  AppStrings.brandFullTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.brandGoldLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  emp.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${emp.role} • ${emp.id}',
                  style: const TextStyle(
                    color: AppColors.colorTextOnDarkMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AntCard(
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'Employee ID',
                  value: emp.id,
                ),
                const Divider(height: 22),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: emp.phone,
                ),
                const Divider(height: 22),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: emp.email,
                ),
                const Divider(height: 22),
                _InfoRow(
                  icon: Icons.map_outlined,
                  label: 'Territory',
                  value: emp.territory,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AntCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: const Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: AppColors.brandForestGreen,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'App Settings & Preferences',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.colorText,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.colorTextTertiary,
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AntButton(
            label: 'Switch / Sign Out Account',
            variant: AntButtonVariant.outlined,
            icon: Icons.logout_rounded,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              service.signOut();
            },
          ),
        ],
      ),
    );

    if (embedded) return bodyContent;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'Sales Profile',
        showLogo: false,
      ),
      body: bodyContent,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.brandForestGreen),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.colorTextTertiary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
