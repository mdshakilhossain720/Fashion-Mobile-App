/// Builds a sized Unsplash CDN URL from a photo id.
String unsplash(String id, {int w = 900}) =>
    'https://images.unsplash.com/photo-$id?auto=format&fit=crop&w=$w&q=75';

abstract final class MockAvatars {
  static final a1 = unsplash('1494790108377-be9c29b29330', w: 200);
  static final a2 = unsplash('1500648767791-00dcc994a43e', w: 200);
  static final a3 = unsplash('1438761681033-6461ffad8d80', w: 200);
  static final a4 = unsplash('1507003211169-0a1dd7228f2d', w: 200);
  static final a5 = unsplash('1517841905240-472988babdf9', w: 200);
  static final a6 = unsplash('1524504388940-b1c1722653e1', w: 200);
}
