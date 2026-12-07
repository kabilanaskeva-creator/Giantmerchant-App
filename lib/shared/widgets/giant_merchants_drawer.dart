import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../models/employee_model.dart';
import 'giant_merchants_logo.dart';

/// Hamburger navigation drawer providing primary WORKSPACE tabs and account
/// controls without additional setup clutter or any attendance module.
class GiantMerchantsDrawer extends StatelessWidget {
  const GiantMerchantsDrawer({
    super.key,
    required this.employee,
    required this.selectedTabIndex,
    required this.onSelectTab,
    required this.onNewOrderTap,
    required this.onSignOutTap,
  });

  final EmployeeModel employee;
  final int selectedTabIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onNewOrderTap;
  final VoidCallback onSignOutTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 288,
      backgroundColor: AppColors.colorBgContainer,
      child: Column(
        children: [
          _DrawerBrandHeader(employee: employee),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              children: [
                const _DrawerSectionLabel('WORKSPACE'),
                _DrawerMenuTile(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  isSelected: selectedTabIndex == 0,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(0);
                  },
                ),
                _DrawerMenuTile(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Sales Order',
                  onTap: () {
                    Navigator.of(context).pop();
                    onNewOrderTap();
                  },
                ),
                _DrawerMenuTile(
                  icon: Icons.people_outline_rounded,
                  label: 'Customers',
                  isSelected: selectedTabIndex == 1,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(1);
                  },
                ),
                _DrawerMenuTile(
                  icon: Icons.description_outlined,
                  label: 'Orders',
                  isSelected: selectedTabIndex == 2,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(2);
                  },
                ),
                _DrawerMenuTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  isSelected: selectedTabIndex == 3,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectTab(3);
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.md,
            ),
            child: Column(
              children: [
                _DrawerMenuTile(
                  icon: Icons.logout_rounded,
                  label: 'Sign Out',
                  iconColor: AppColors.colorError,
                  textColor: AppColors.colorError,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSignOutTap();
                  },
                ),
                const SizedBox(height: 6),
                const Text(
                  '${AppStrings.brandFullTitle} • v1.0.0',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.colorTextTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerBrandHeader extends StatelessWidget {
  const _DrawerBrandHeader({required this.employee});

  final EmployeeModel employee;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.brandBlack,
        border: Border(
          bottom: BorderSide(color: AppColors.brandGold, width: 2),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const GiantMerchantsLogo(size: 52, showGoldRing: true),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.appTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'FOOD PRODUCTS',
                          style: TextStyle(
                            color: AppColors.brandGoldLight,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.heroDarkBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2D2820)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: AppColors.brandGoldLight,
                      child: Text(
                        employee.initial,
                        style: const TextStyle(
                          color: AppColors.brandBlack,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${employee.id} • ${employee.role}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.colorTextOnDarkSubtle,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  const _DrawerSectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.colorTextTertiary,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _DrawerMenuTile extends StatelessWidget {
  const _DrawerMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.iconColor,
    this.textColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final Color? iconColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final activeIconColor =
        iconColor ?? (isSelected ? AppColors.brandGoldDeep : AppColors.navInactive);
    final activeTextColor =
        textColor ?? (isSelected ? AppColors.brandGoldDeep : AppColors.colorTextBody);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.brandGoldSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        leading: Icon(icon, size: 20, color: activeIconColor),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: activeTextColor,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
