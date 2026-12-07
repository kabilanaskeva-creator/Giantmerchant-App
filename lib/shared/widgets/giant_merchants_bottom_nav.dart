import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// 5-slot footer navigation bar replacing the sidebar drawer:
/// Home, Customers, center raised Gold `+ Sales Order`, Orders, Profile.
class GiantMerchantsBottomNav extends StatelessWidget {
  const GiantMerchantsBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
    required this.onNewOrderTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onNewOrderTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorBgContainer,
        border: Border(
          top: BorderSide(color: AppColors.brandGoldBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1206452F),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FooterNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                selected: selectedIndex == 0,
                onTap: () => onSelectTab(0),
              ),
              _FooterNavItem(
                icon: Icons.people_outline_rounded,
                activeIcon: Icons.people_rounded,
                label: 'Customers',
                selected: selectedIndex == 1,
                onTap: () => onSelectTab(1),
              ),
              _CenterSalesOrderButton(onTap: onNewOrderTap),
              _FooterNavItem(
                icon: Icons.description_outlined,
                activeIcon: Icons.description_rounded,
                label: 'Orders',
                selected: selectedIndex == 2,
                onTap: () => onSelectTab(2),
              ),
              _FooterNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
                selected: selectedIndex == 3,
                onTap: () => onSelectTab(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterNavItem extends StatelessWidget {
  const _FooterNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppColors.brandForestGreen : AppColors.colorTextSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.brandGoldSurface,
        highlightColor: AppColors.brandGoldHover,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterSalesOrderButton extends StatelessWidget {
  const _CenterSalesOrderButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        key: const Key('footer_sales_order_btn'),
        onTap: onTap,
        splashColor: AppColors.brandGoldSurface,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -14,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandGold,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.brandGoldLight,
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x30043B29),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.add_rounded,
                  size: 24,
                  color: AppColors.brandDarkForestGreen,
                ),
              ),
            ),
            const Positioned(
              bottom: 7,
              child: Text(
                'Sales Order',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.colorTextSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
