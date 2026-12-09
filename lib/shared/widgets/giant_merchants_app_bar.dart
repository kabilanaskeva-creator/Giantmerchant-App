import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../components/ant_badge.dart';
import 'giant_merchants_logo.dart';
// import 'gold_diamond_pattern.dart';

/// Top AppBar matching the Giant Merchants obsidian bar with gold bottom line,
/// exact circular logo emblem, title, and Ant Design notification bell badge.
class GiantMerchantsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const GiantMerchantsAppBar({
    super.key,
    this.title = AppStrings.appTitle,
    this.titleWidget,
    this.showLogo = true,
    this.showMenuButton = false,
    this.notificationCount = 0,
    this.onMenuTap,
    this.onBackTap,
    this.onNotificationTap,
    this.onLogoTap,
    this.actions,
  });

  final String title;
  final Widget? titleWidget;
  final bool showLogo;
  final bool showMenuButton;
  final int notificationCount;
  final VoidCallback? onMenuTap;
  final VoidCallback? onBackTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onLogoTap;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final hasDrawer = showMenuButton;
    final showLeadingBack = !hasDrawer && canPop;

    return Material(
      color: AppColors.brandForestGreen,
      child: Stack(
        children: [
          // const Positioned.fill(
          //   child: GoldDiamondPattern(
          //     opacity: 0.20,
          //     cellSize: 26,
          //     diamondRadius: 8.5,
          //     showTopHairline: true,
          //   ),
          // ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                automaticallyImplyLeading: showLeadingBack,
            leading: hasDrawer
                ? Builder(
                    builder: (ctx) => IconButton(
                      tooltip: 'Menu',
                      onPressed:
                          onMenuTap ?? () => Scaffold.maybeOf(ctx)?.openDrawer(),
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  )
                : showLeadingBack
                    ? IconButton(
                        tooltip: 'Back',
                        onPressed:
                            onBackTap ?? () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      )
                    : null,
            leadingWidth: (hasDrawer || showLeadingBack) ? 48 : null,
            iconTheme: const IconThemeData(color: Colors.white),
            titleSpacing: (showLeadingBack || hasDrawer) ? 2 : 16,
            title: Row(
              children: [
                if (showLogo) ...[
                  GestureDetector(
                    onTap: onLogoTap,
                    child: const GiantMerchantsLogo(
                      size: 30,
                      showGoldRing: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: titleWidget ??
                      Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                ),
              ],
            ),
            actions: [
              ...?actions,
              if (onNotificationTap != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: IconButton(
                    tooltip: 'Notifications',
                    onPressed: onNotificationTap,
                    icon: AntBadge(
                      count: notificationCount,
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Container(
            height: 2,
            width: double.infinity,
            color: AppColors.brandGold,
          ),
            ],
          ),
        ],
      ),
    );
  }
}
