import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_input.dart';
import '../../shared/widgets/giant_merchants_logo.dart';
// import '../../shared/widgets/gold_diamond_pattern.dart';

/// Animated sign-in screen featuring the Giant Merchants logo with a golden
/// breathing aura and staggered entrance transitions.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Basha');
  final _pinController = TextEditingController(text: '1234');

  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  bool _obscurePin = true;
  bool _isSubmitting = false;
  Timer? _signInTimer;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.70, curve: Curves.easeOutCubic),
      ),
    );
    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.20, 0.70, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.95, curve: Curves.easeOutCubic),
      ),
    );
    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.35, 0.95, curve: Curves.easeOut),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _signInTimer?.cancel();
    _entranceController.dispose();
    _pulseController.dispose();
    _nameController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _signIn() {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    _signInTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      SalesScope.of(context).signIn(employeeName: _nameController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandDarkForestGreen,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.brandDarkForestGreen,
              AppColors.brandForestGreen,
              AppColors.brandDarkForestGreen,
            ],
          ),
        ),
        child: Stack(
          children: [
            // const Positioned.fill(
            //   child: GoldDiamondPattern(
            //     opacity: 0.16,
            //     cellSize: 32,
            //     diamondRadius: 10.5,
            //   ),
            // ),
            SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final t = _pulseController.value;
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color.fromRGBO(
                                    233,
                                    198,
                                    109,
                                    0.18 + (0.20 * t),
                                  ),
                                  blurRadius: 18 + (14 * t),
                                  spreadRadius: 1 + (3 * t),
                                ),
                              ],
                            ),
                            child: child,
                          );
                        },
                        child: const GiantMerchantsLogo(
                          size: 124,
                          showGoldRing: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: const Column(
                        children: [
                          Text(
                            AppStrings.brandFullTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.brandGoldLight,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            AppStrings.brandSubtitle,
                            style: TextStyle(
                              color: AppColors.colorTextOnDarkMuted,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FadeTransition(
                    opacity: _cardFade,
                    child: SlideTransition(
                      position: _cardSlide,
                      child: AntCard(
                        borderRadius: AppSpacing.radiusXl,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        backgroundColor: AppColors.brandGoldSurface,
                        borderColor: AppColors.brandGold,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sales Representative Sign In',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.colorTextHeading,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AntInput(
                                label: 'Employee Name',
                                controller: _nameController,
                                prefixIcon: Icons.person_outline,
                                isRequired: true,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Enter your name'
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AntInput(
                                label: 'Access PIN',
                                controller: _pinController,
                                prefixIcon: Icons.lock_outline,
                                keyboardType: TextInputType.number,
                                obscureText: _obscurePin,
                                isRequired: true,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePin ? 'Show PIN' : 'Hide PIN',
                                  onPressed: () => setState(
                                    () => _obscurePin = !_obscurePin,
                                  ),
                                  icon: Icon(
                                    _obscurePin
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 18,
                                    color: AppColors.colorTextTertiary,
                                  ),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().length < 4)
                                        ? 'Enter 4-digit PIN'
                                        : null,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting ? null : _signIn,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.brandForestGreen,
                                    disabledBackgroundColor:
                                        AppColors.brandDarkForestGreen,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    side: const BorderSide(
                                      color: AppColors.brandGold,
                                      width: 1,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: _isSubmitting
                                        ? const Row(
                                            key: ValueKey('signing_in'),
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color:
                                                      AppColors.brandGoldLight,
                                                ),
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                'Signing in...',
                                                style: TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          )
                                        : const Row(
                                            key: ValueKey('sign_in_idle'),
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  'Enter Sales Dashboard',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                                color:
                                                    AppColors.brandGoldLight,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
          ],
        ),
      ),
    );
  }
}
