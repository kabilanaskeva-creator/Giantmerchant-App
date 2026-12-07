import 'package:flutter/material.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/navigation/main_shell_screen.dart';
import 'services/sales_data_service.dart';

void main() {
  runApp(GiantMerchantsApp());
}

/// Root widget launching the branded Giant Merchants splash animation,
/// then smoothly transitioning to the Home Dashboard or animated Login screen.
class GiantMerchantsApp extends StatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  GiantMerchantsApp({
    super.key,
    SalesDataService? service,
    this.skipSplash = false,
    this.splashDuration = const Duration(milliseconds: 1800),
  }) : service = service ?? SalesDataService();

  final SalesDataService service;
  final bool skipSplash;
  final Duration splashDuration;

  @override
  State<GiantMerchantsApp> createState() => _GiantMerchantsAppState();
}

class _GiantMerchantsAppState extends State<GiantMerchantsApp> {
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = !widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    return SalesScope(
      service: widget.service,
      child: MaterialApp(
        navigatorKey: GiantMerchantsApp.navigatorKey,
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) {
            final sales = SalesScope.of(context);
            final Widget screen;
            if (_showingSplash) {
              screen = SplashScreen(
                key: const ValueKey('splash'),
                duration: widget.splashDuration,
                onFinished: () {
                  if (mounted) setState(() => _showingSplash = false);
                },
              );
            } else if (sales.isAuthenticated) {
              screen = const MainShellScreen(key: ValueKey('main_shell'));
            } else {
              screen = const LoginScreen(key: ValueKey('login'));
            }

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: screen,
            );
          },
        ),
      ),
    );
  }
}
