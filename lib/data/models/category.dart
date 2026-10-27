import 'package:flutter/widgets.dart';

enum CategoryId {
  men,
  women,
  kids,
  sport,
  home,
  travel,
  saree,
  pantsShirts,
  attar,
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.label,
    required this.tagline,
    required this.imageUrl,
    required this.icon,
  });

  final CategoryId id;

  /// Full collection name, e.g. "Home & Living".
  final String name;

  /// Short label for chips and compact cards, e.g. "Home".
  final String label;
  final String tagline;
  final String imageUrl;
  final IconData icon;

  String get slug => id.name;
}
