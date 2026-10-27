import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/context_ext.dart';
import 'app_startup.dart';

/// Hard ceiling so the splash can never hang, whatever startup does.
const _maxWait = Duration(seconds: 8);

/// Branded launch screen: staggered intro while [appStartupProvider] runs,
/// then a fade hand-off to the resolved destination.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  late final _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  late final _loader = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  // Staggered intro timeline (fractions of [_intro]).
  late final _screenFade = _interval(0, 0.25, Curves.easeOut);
  late final _logoFade = _interval(0.05, 0.4, Curves.easeOut);
  late final _logoScale = Tween(
    begin: 0.6,
    end: 1.0,
  ).animate(_interval(0.05, 0.55, Curves.easeOutBack));
  late final _nameFade = _interval(0.3, 0.65, Curves.easeOut);
  late final _nameSlide = _slideUp(_interval(0.3, 0.7, Curves.easeOutCubic));
  late final _rule = _interval(0.5, 0.8, Curves.easeOutCubic);
  late final _taglineFade = _interval(0.55, 0.9, Curves.easeOut);
  late final _taglineSlide = _slideUp(
    _interval(0.55, 0.95, Curves.easeOutCubic),
  );
  late final _loaderFade = _interval(0.75, 1, Curves.easeOut);

  late final _exitFade = ReverseAnimation(
    CurvedAnimation(parent: _exit, curve: Curves.easeInCubic),
  );
  late final _exitScale = Tween(
    begin: 1.0,
    end: 1.04,
  ).animate(CurvedAnimation(parent: _exit, curve: Curves.easeInCubic));

  bool _started = false;
  bool _navigated = false;
  bool _reduceMotion = false;

  Animation<double> _interval(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _intro,
        curve: Interval(begin, end, curve: curve),
      );

  Animation<Offset> _slideUp(Animation<double> parent) =>
      Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(parent);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1;
    } else {
      _ambient.repeat(reverse: true);
      _loader.repeat();
    }
    _boot();
  }

  Future<void> _boot() async {
    // Start startup work first so it runs alongside the intro.
    final destination = _resolveDestination();
    if (!_reduceMotion) await _intro.forward();
    final route = await destination;

    if (!mounted || _navigated) return;
    _navigated = true;
    if (!_reduceMotion) await _exit.forward();
    if (!mounted) return;
    context.go(route);
  }

  /// Never throws: any failure or overrun falls back to Home.
  Future<String> _resolveDestination() async {
    try {
      return await ref
          .read(appStartupProvider.future)
          .timeout(_maxWait, onTimeout: () => Routes.home);
    } catch (e) {
      debugPrint('Startup failed, continuing to Home: $e');
      return Routes.home;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _ambient.dispose();
    _loader.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shortest = context.screenSize.shortestSide;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: _AmbientBackground(animation: _ambient)),
            FadeTransition(
              opacity: _exitFade,
              child: FadeTransition(
                opacity: _screenFade,
                child: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: AppSpacing.pagePadding,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ScaleTransition(
                                scale: _exitScale,
                                child: _brand(shortest),
                              ),
                            ),
                          ),
                        ),
                      ),
                      FadeTransition(
                        opacity: _loaderFade,
                        child: _LoadingBar(
                          animation: _loader,
                          animate: !_reduceMotion,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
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

  Widget _brand(double shortest) {
    final c = context.colors;
    final logoSize = (shortest * 0.24).clamp(84.0, 120.0);
    final nameSize = (shortest * 0.11).clamp(36.0, 52.0);
    final nameSpacing = nameSize * 0.32;
    const taglineSpacing = 3.6;

    return Semantics(
      container: true,
      label: '${AppConstants.appName}. ${AppConstants.tagline}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: _BrandMark(size: logoSize),
              ),
            ),
            SizedBox(height: logoSize * 0.34),
            ClipRect(
              child: FadeTransition(
                opacity: _nameFade,
                child: SlideTransition(
                  position: _nameSlide,
                  child: Padding(
                    // Offsets the trailing letter-spacing so it centres.
                    padding: EdgeInsets.only(left: nameSpacing),
                    child: Text(
                      AppConstants.appName,
                      style: AppTheme.display(context.text.displaySmall)
                          .copyWith(
                            fontSize: nameSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: nameSpacing,
                            height: 1.1,
                            color: c.textPrimary,
                          ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizeTransition(
              sizeFactor: _rule,
              axis: Axis.horizontal,
              alignment: Alignment.center,
              child: Container(width: 40, height: 1, color: c.accent),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRect(
              child: FadeTransition(
                opacity: _taglineFade,
                child: SlideTransition(
                  position: _taglineSlide,
                  child: Padding(
                    padding: const EdgeInsets.only(left: taglineSpacing),
                    child: Text(
                      AppConstants.tagline.toUpperCase(),
                      style: context.text.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: taglineSpacing,
                        color: c.textSecondary,
                      ),
                    ),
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

/// Circular monogram: high-contrast fill with a fine gold inner ring.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.inverse,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.07),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.accent, width: 1),
        ),
        child: Center(
          child: Text(
            AppConstants.appName.substring(0, 1),
            style: AppTheme.display(context.text.displaySmall).copyWith(
              fontSize: size * 0.46,
              fontWeight: FontWeight.w600,
              height: 1,
              color: c.onInverse,
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft drifting accent glow over a subtle vertical gradient.
class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final glow = c.accent.withValues(alpha: context.isDark ? 0.10 : 0.14);
    final drift = CurvedAnimation(parent: animation, curve: Curves.easeInOut);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.background, c.surface],
        ),
      ),
      child: AnimatedBuilder(
        animation: drift,
        builder: (_, _) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.lerp(
                const Alignment(-0.7, -0.55),
                const Alignment(0.6, -0.15),
                drift.value,
              )!,
              radius: 1.1,
              colors: [glow, glow.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slim track with a gold segment gliding across it.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.animation, required this.animate});

  final Animation<double> animation;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final segment = FractionallySizedBox(
      widthFactor: 0.4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: AppRadius.chip,
        ),
      ),
    );
    final slide = CurvedAnimation(parent: animation, curve: Curves.easeInOut);

    return Semantics(
      label: 'Loading',
      child: ClipRRect(
        borderRadius: AppRadius.chip,
        child: SizedBox(
          width: 64,
          height: 2,
          child: ColoredBox(
            color: c.border,
            child: animate
                ? AnimatedBuilder(
                    animation: slide,
                    builder: (_, child) => Align(
                      alignment: Alignment(-2.6 + 5.2 * slide.value, 0),
                      child: child,
                    ),
                    child: segment,
                  )
                : Center(child: segment),
          ),
        ),
      ),
    );
  }
}
