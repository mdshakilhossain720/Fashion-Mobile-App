import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/rating_widget.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/mock/mock_content.dart';
import '../../../data/mock/mock_images.dart';
import '../../../data/models/content.dart';
import '../../../data/repositories/product_repository.dart';

/// Full-width membership promo.
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: ClipRRect(
        borderRadius: AppRadius.cardLarge,
        child: SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(unsplash('1441986300917-64674bd600d8', w: 1200)),
              const ColoredBox(color: Color(0x99000000)),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'NOVA CIRCLE',
                      style: context.text.labelSmall?.copyWith(
                        color: AppColors.accent,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Members save 10%\non every order',
                      maxLines: 2,
                      style: AppTheme.display(context.text.headlineSmall)
                          .copyWith(color: Colors.white, height: 1.15),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    InkWell(
                      onTap: () => context.push(Routes.signup),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Join free',
                            style: context.text.labelLarge?.copyWith(
                              color: Colors.white,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.accent,
                              decorationThickness: 2,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            LucideIcons.arrowRight,
                            size: 16,
                            color: Colors.white,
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

class TrendingCollectionsSection extends StatelessWidget {
  const TrendingCollectionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = 250.w.clamp(230.0, 320.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Trending Collections',
          subtitle: 'Curated edits our stylists love',
          onViewAll: () =>
              context.push(Routes.section(ProductSection.trending)),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pagePadding,
            itemCount: mockTrendingCollections.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => SizedBox(
              width: width,
              child: _CollectionTile(collection: mockTrendingCollections[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.collection});

  final TrendingCollection collection;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.collection(collection.category)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(collection.imageUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xB3000000), Colors.transparent],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    collection.title,
                    style: AppTheme.display(context.text.titleLarge)
                        .copyWith(color: Colors.white, fontSize: 20),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    collection.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = 270.w.clamp(250.0, 340.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Loved by Customers',
          subtitle: '4.8 average from 12,000+ reviews',
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pagePadding,
            itemCount: mockReviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => SizedBox(
              width: width,
              child: ReviewCard(review: mockReviews[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, this.expanded = false});

  final CustomerReview review;

  /// Shows full text (used on product details).
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox.square(
                  dimension: 38,
                  child: AppNetworkImage(
                    review.avatarUrl,
                    compactFallback: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      '${review.location} · ${formatDate(review.date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.quote, size: 20, color: c.accent),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          RatingStars(rating: review.rating, size: 15),
          const SizedBox(height: AppSpacing.sm),
          if (expanded)
            Text(review.text, style: context.text.bodyMedium)
          else
            Expanded(
              child: Text(
                review.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            ),
          if (review.productName != null && !expanded)
            Text(
              'on ${review.productName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}

class JournalSection extends StatelessWidget {
  const JournalSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = 240.w.clamp(220.0, 300.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Style Journal',
          subtitle: 'Stories, guides and trends',
          onViewAll: () => context.push(Routes.blog),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.pagePadding,
            itemCount: mockBlogPosts.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => SizedBox(
              width: width,
              child: JournalCard(post: mockBlogPosts[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class JournalCard extends StatelessWidget {
  const JournalCard({super.key, required this.post});

  final BlogPost post;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.card,
      onTap: () => context.push(Routes.blogPost(post.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppNetworkImage(post.imageUrl, borderRadius: AppRadius.card),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${post.topic.toUpperCase()}  ·  ${post.readMinutes} MIN READ',
            style: context.text.labelSmall?.copyWith(
              color: context.colors.accent,
              fontSize: 9.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            post.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall?.copyWith(height: 1.3),
          ),
        ],
      ),
    );
  }
}

/// Lightweight footer with service highlights and support links.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const perks = [
      (LucideIcons.truck, 'Free delivery', 'Orders over ৳3,000'),
      (LucideIcons.rotateCcw, 'Easy returns', 'Within 7 days'),
      (LucideIcons.shieldCheck, 'Secure checkout', 'Cash on delivery'),
      (LucideIcons.headphones, 'Here to help', '10am – 10pm daily'),
    ];

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      color: c.surface,
      child: Column(
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 2.6,
            children: [
              for (final (icon, title, sub) in perks)
                Row(
                  children: [
                    Icon(icon, size: 22, color: c.accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMedium,
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          // Wrap(
          //   alignment: WrapAlignment.center,
          //   spacing: AppSpacing.xs,
          //   children: [
          //     for (final (label, route) in const [
          //       ('About', Routes.about),
          //       ('Contact', Routes.contact),
          //       ('FAQ', Routes.faq),
          //       ('Journal', Routes.blog),
          //     ])
          //       TextButton(
          //         onPressed: () => context.push(route),
          //         child: Text(label, style: context.text.labelMedium),
          //       ),
          //   ],
          // ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'NOVA',
            style: AppTheme.display(context.text.titleLarge)
                .copyWith(letterSpacing: 6),
          ),
          const SizedBox(height: 4),
          Text(
            '© 2026 NOVA Fashion · Demo app, no real orders',
            style: context.text.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
