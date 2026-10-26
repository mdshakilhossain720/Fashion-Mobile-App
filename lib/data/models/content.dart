/// Lightweight content models for marketing, editorial and support screens.
library;

import 'category.dart';

class BannerSlide {
  const BannerSlide({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.category,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String imageUrl;

  /// Collection opened by the CTA; `null` opens Shop All.
  final CategoryId? category;
}

class CustomerReview {
  const CustomerReview({
    required this.name,
    required this.avatarUrl,
    required this.rating,
    required this.date,
    required this.text,
    this.productName,
    this.location = 'Dhaka',
  });

  final String name;
  final String avatarUrl;
  final double rating;
  final DateTime date;
  final String text;
  final String? productName;
  final String location;
}

class BlogPost {
  const BlogPost({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.body,
    required this.imageUrl,
    required this.author,
    required this.date,
    required this.readMinutes,
    required this.topic,
    this.quote,
    this.relatedCategory,
  });

  final String id;
  final String title;
  final String excerpt;
  final List<String> body;
  final String imageUrl;
  final String author;
  final DateTime date;
  final int readMinutes;
  final String topic;
  final String? quote;
  final CategoryId? relatedCategory;
}

class TrendingCollection {
  const TrendingCollection({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final CategoryId category;
}

class FaqItem {
  const FaqItem({
    required this.group,
    required this.question,
    required this.answer,
  });

  final String group;
  final String question;
  final String answer;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.kind,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime time;

  /// One of: order, promo, wishlist, account.
  final String kind;
  final bool read;

  AppNotification markRead() => AppNotification(
        id: id,
        title: title,
        body: body,
        time: time,
        kind: kind,
        read: true,
      );
}

class DemoUser {
  const DemoUser({
    required this.name,
    required this.email,
    this.phone = '01712345678',
    this.avatarUrl,
  });

  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join().toUpperCase();
  }

  String get firstName => name.trim().split(' ').first;
}
