import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../data/mock/mock_content.dart';
import '../../../data/models/content.dart';
import '../home_providers.dart';

/// Auto-advancing promotional slider with parallax imagery.
class HeroCarousel extends ConsumerStatefulWidget {
  const HeroCarousel({super.key});

  @override
  ConsumerState<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends ConsumerState<HeroCarousel> {
  late final PageController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: ref.read(heroIndexProvider));
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      final next = (ref.read(heroIndexProvider) + 1) % mockBanners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(heroIndexProvider);
    final width = context.screenSize.width;
    final height = (width * 1.08).clamp(360.0, 540.0);

    return Column(
      children: [
        SizedBox(
          height: height,
          child: Listener(
            // Pause auto-play while the user interacts.
            onPointerDown: (_) => _timer?.cancel(),
            onPointerUp: (_) => _startAutoPlay(),
            child: PageView.builder(
              controller: _controller,
              itemCount: mockBanners.length,
              onPageChanged: ref.read(heroIndexProvider.notifier).set,
              itemBuilder: (context, i) => AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final page = _controller.position.hasContentDimensions
                      ? (_controller.page ?? index.toDouble())
                      : index.toDouble();
                  final delta = (page - i).clamp(-1.0, 1.0);
                  return Padding(
                    padding: AppSpacing.pagePadding,
                    child: _HeroSlide(slide: mockBanners[i], parallax: delta),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Dots(
          count: mockBanners.length,
          index: index,
          onTap: (i) {
            _controller.animateToPage(
              i,
              duration: AppDurations.slow,
              curve: Curves.easeInOutCubic,
            );
          },
        ),
      ],
    );
  }
}

class _HeroSlide extends StatelessWidget {
  const _HeroSlide({required this.slide, required this.parallax});

  final BannerSlide slide;

  /// -1..1 offset of this page from the viewport centre.
  final double parallax;

  @override
  Widget build(BuildContext context) {
    void open() => context.push(
      slide.category == null ? Routes.shop : Routes.collection(slide.category!),
    );

    return GestureDetector(
      onTap: open,
      child: ClipRRect(
        borderRadius: AppRadius.cardLarge,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(
              slide.imageUrl,
              alignment: Alignment(parallax * 0.8, -0.2),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1],
                  colors: [Colors.transparent, Color(0xC7000000)],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              bottom: AppSpacing.xl,
              child: Opacity(
                opacity: (1 - parallax.abs() * 1.4).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(parallax * -40, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slide.eyebrow,
                        style: context.text.labelSmall?.copyWith(
                          color: AppColors.accent,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        slide.title,
                        maxLines: 2,
                        style: AppTheme.display(context.text.displaySmall)
                            .copyWith(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              height: 1.1,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        slide.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: open,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.chip,
                          ),
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(LucideIcons.arrowRight, size: 16),
                        label: const Text('Shop Now'),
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

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return GestureDetector(
          onTap: () => onTap(i),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
            child: AnimatedContainer(
              duration: AppDurations.medium,
              curve: Curves.easeOutCubic,
              width: active ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? c.textPrimary : c.border,
                borderRadius: AppRadius.chip,
              ),
            ),
          ),
        );
      }),
    );
  }
}
