import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_theme.dart';
import '../utils/context_ext.dart';

/// Network image with a shimmering placeholder and a branded fallback
/// when the image fails to load (offline, 404, etc.).
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.alignment = Alignment.center,
    this.compactFallback = false,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Alignment alignment;

  /// Hides the "NOVA" wordmark in tiny thumbnails.
  final bool compactFallback;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (_, _) => const _ImageShimmer(),
      errorWidget: (_, _, _) => _ImageFallback(compact: compactFallback),
    );
    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}

class _ImageShimmer extends StatefulWidget {
  const _ImageShimmer();

  @override
  State<_ImageShimmer> createState() => _ImageShimmerState();
}

class _ImageShimmerState extends State<_ImageShimmer>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.surface;
    final highlight = context.colors.border.withValues(alpha: 0.6);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1.5 + 3 * _c.value, -0.3),
            end: Alignment(-0.5 + 3 * _c.value, 0.3),
            colors: [base, highlight, base],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.surface,
      child: Center(
        child: compact
            ? Icon(LucideIcons.image, size: 18, color: c.textSecondary)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.imageOff, size: 22, color: c.textSecondary),
                  const SizedBox(height: 6),
                  Text(
                    'NOVA',
                    style: AppTheme.display(context.text.labelLarge).copyWith(
                      color: c.textSecondary,
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
