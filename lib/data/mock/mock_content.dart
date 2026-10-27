import '../models/category.dart';
import '../models/content.dart';
import 'mock_images.dart';

final mockBanners = <BannerSlide>[
  BannerSlide(
    eyebrow: 'AUTUMN / WINTER 26',
    title: 'New Season,\nNew Style',
    subtitle: 'Fresh silhouettes for the months ahead.',
    imageUrl: unsplash('1515886657613-9f3515b0c78f', w: 1200),
  ),
  BannerSlide(
    eyebrow: 'THE BASICS EDIT',
    title: 'Everyday\nEssentials',
    subtitle: 'Wardrobe heroes from ৳790.',
    imageUrl: unsplash('1490481651871-ab68de25d43d', w: 1200),
    category: CategoryId.men,
  ),
  BannerSlide(
    eyebrow: 'HANDWOVEN HERITAGE',
    title: 'Elegant Saree\nCollection',
    subtitle: 'Jamdani, silk and Tangail weaves.',
    imageUrl: unsplash('1610030469983-98e550d6193c', w: 1200),
    category: CategoryId.saree,
  ),
  BannerSlide(
    eyebrow: 'ATTAR & PERFUMES',
    title: 'The Art of\nFragrance',
    subtitle: 'Alcohol-free attars and fine perfume.',
    imageUrl: unsplash('1541643600914-78b084683601', w: 1200),
    category: CategoryId.attar,
  ),
  BannerSlide(
    eyebrow: 'NOVA ACTIVE',
    title: 'Move Beyond\nLimits',
    subtitle: 'Performance wear built to move.',
    imageUrl: unsplash('1517836357463-d25dfeac3438', w: 1200),
    category: CategoryId.sport,
  ),
];

final mockTrendingCollections = <TrendingCollection>[
  TrendingCollection(
    title: 'Festive Edit',
    subtitle: 'Sarees & kurtas for celebration',
    imageUrl: unsplash('1617114919297-3c8ddb01f599'),
    category: CategoryId.saree,
  ),
  TrendingCollection(
    title: 'Weekend Away',
    subtitle: 'Bags and travel essentials',
    imageUrl: unsplash('1503220317375-aaad61436b1b'),
    category: CategoryId.travel,
  ),
  TrendingCollection(
    title: 'Quiet Luxury',
    subtitle: 'Refined tailoring in neutrals',
    imageUrl: unsplash('1507679799987-c73779587ccf'),
    category: CategoryId.pantsShirts,
  ),
  TrendingCollection(
    title: 'Slow Living',
    subtitle: 'Textures for a calmer home',
    imageUrl: unsplash('1555041469-a586c61ea9bc'),
    category: CategoryId.home,
  ),
];

final mockReviews = <CustomerReview>[
  CustomerReview(
    name: 'Nusrat Jahan',
    avatarUrl: MockAvatars.a1,
    rating: 5,
    date: DateTime(2026, 10, 12),
    productName: "Women's Elegant Saree",
    text:
        'The drape and zari border are even more beautiful in person. '
        'Packaging felt truly premium — wore it to my cousin\'s wedding!',
  ),
  CustomerReview(
    name: 'Tanvir Ahmed',
    avatarUrl: MockAvatars.a2,
    rating: 4.5,
    date: DateTime(2026, 10, 4),
    location: 'Chattogram',
    productName: 'Premium Cotton Shirt',
    text:
        'Great fit through the shoulders and the fabric breathes well in '
        'the heat. Delivery took just two days.',
  ),
  CustomerReview(
    name: 'Sadia Rahman',
    avatarUrl: MockAvatars.a3,
    rating: 5,
    date: DateTime(2026, 9, 27),
    productName: 'Premium Attar 12ml',
    text:
        'Lasts the whole day without being overpowering. I keep getting '
        'compliments. Already ordered a second bottle as a gift.',
  ),
  CustomerReview(
    name: 'Arif Hossain',
    avatarUrl: MockAvatars.a4,
    rating: 4.5,
    date: DateTime(2026, 9, 18),
    location: 'Sylhet',
    productName: 'Travel Backpack',
    text:
        'Survived a rainy trek in Sreemangal and everything stayed dry. '
        'The hidden passport pocket is genius.',
  ),
  CustomerReview(
    name: 'Mim Chowdhury',
    avatarUrl: MockAvatars.a5,
    rating: 5,
    date: DateTime(2026, 9, 9),
    productName: "Women's Casual Dress",
    text:
        'Light, flattering and so comfortable. True to size — I would buy '
        'every colour if I could.',
  ),
];

final mockBlogPosts = <BlogPost>[
  BlogPost(
    id: 'b1',
    title: 'How to Build a Capsule Wardrobe for Dhaka Weather',
    excerpt:
        'Twelve breathable pieces that mix, match and carry you through '
        'humid summers and mild winters.',
    imageUrl: unsplash('1434389677669-e08b4cac3105', w: 1200),
    author: 'Farhana Kabir',
    date: DateTime(2026, 10, 18),
    readMinutes: 6,
    topic: 'Style Guide',
    relatedCategory: CategoryId.men,
    quote: 'Buy less, choose well, and let fabric do the hard work.',
    body: [
      'A capsule wardrobe is less about owning fewer things and more about '
          'owning the right things. In a climate like ours, that starts with '
          'fabric: cotton, linen and lightweight blends that breathe.',
      'Begin with a neutral foundation — two crisp shirts, a pair of '
          'well-cut chinos, slim denim and a relaxed tee in white and black. '
          'These pieces anchor everything else.',
      'Add character with one or two statement items: a festive kurta, a '
          'textured overshirt, or a printed dress you genuinely love. The '
          'goal is a wardrobe where nearly everything works together.',
      'Finally, invest in care. Wash cold, dry in shade and steam instead '
          'of ironing where you can — your clothes will reward you with years '
          'of wear.',
    ],
  ),
  BlogPost(
    id: 'b2',
    title: 'The Quiet Revival of Jamdani',
    excerpt:
        'Inside the looms of Rupganj, where a 2,000-year-old craft is being '
        'woven into modern wardrobes.',
    imageUrl: unsplash('1617114919297-3c8ddb01f599', w: 1200),
    author: 'Rafiq Islam',
    date: DateTime(2026, 10, 6),
    readMinutes: 8,
    topic: 'Culture',
    relatedCategory: CategoryId.saree,
    quote: 'Every motif is woven by memory — there is no pattern sheet.',
    body: [
      'Jamdani is recognised by UNESCO as an Intangible Cultural Heritage, '
          'yet for many weavers the craft is simply family life — passed from '
          'parent to child across generations.',
      'Each motif is inlaid by hand as the fabric is woven, which is why a '
          'single saree can take anywhere from two weeks to several months.',
      'A new generation of designers is reinterpreting the weave in softer '
          'palettes and lighter counts, making it wearable far beyond '
          'weddings and festivals.',
    ],
  ),
  BlogPost(
    id: 'b3',
    title: 'Attar 101: Choosing a Signature Scent',
    excerpt:
        'From oud to rose, a beginner\'s guide to concentrated perfume oils '
        'and how to wear them.',
    imageUrl: unsplash('1594633312681-425c7b97ccd1', w: 1200),
    author: 'Sabrina Haque',
    date: DateTime(2026, 9, 22),
    readMinutes: 5,
    topic: 'Fragrance',
    relatedCategory: CategoryId.attar,
    quote: 'Apply to pulse points, then leave it alone — don\'t rub.',
    body: [
      'Attars are concentrated, alcohol-free perfume oils. Because they '
          'contain no alcohol, they sit closer to the skin and evolve slowly '
          'through the day.',
      'Start by sampling the big families: woody (oud, sandalwood), floral '
          '(rose, jasmine) and fresh (vetiver, citrus). Wear each for a full '
          'day before deciding.',
      'A single dab on the wrists and behind the ears is plenty. Store '
          'bottles away from heat and sunlight to preserve their character.',
    ],
  ),
  BlogPost(
    id: 'b4',
    title: 'Five Trends Defining This Season',
    excerpt:
        'Relaxed tailoring, earthy tones and the return of texture — here is '
        'what we are wearing now.',
    imageUrl: unsplash('1509631179647-0177331693ae', w: 1200),
    author: 'Farhana Kabir',
    date: DateTime(2026, 9, 10),
    readMinutes: 4,
    topic: 'Trends',
    relatedCategory: CategoryId.women,
    body: [
      'Relaxed tailoring continues to dominate: wide trousers, softly '
          'structured blazers and shirts worn open over tees.',
      'Earth tones — sand, olive and terracotta — replace stark brights, '
          'pairing beautifully with gold accessories.',
      'Texture is back, from waffle knits to slubby linen, adding depth to '
          'otherwise minimal outfits.',
    ],
  ),
];

const mockFaqs = <FaqItem>[
  FaqItem(
    group: 'Orders',
    question: 'How do I track my order?',
    answer:
        'Go to Profile → My Orders and open any order to see its live '
        'tracking timeline. We also send SMS updates at every step.',
  ),
  FaqItem(
    group: 'Orders',
    question: 'Can I change or cancel an order?',
    answer:
        'Orders can be changed or cancelled within 2 hours of placing them '
        'by contacting our care team.',
  ),
  FaqItem(
    group: 'Shipping',
    question: 'How long does delivery take?',
    answer:
        'Standard delivery takes 3–5 business days nationwide. Express '
        'delivery inside Dhaka arrives in 1–2 business days.',
  ),
  FaqItem(
    group: 'Shipping',
    question: 'Is shipping free?',
    answer: 'Yes — all orders over ৳3,000 ship free with standard delivery.',
  ),
  FaqItem(
    group: 'Returns',
    question: 'What is your return policy?',
    answer:
        'Unworn items with tags can be returned within 7 days of delivery. '
        'Attar, perfumes and innerwear are non-returnable for hygiene reasons.',
  ),
  FaqItem(
    group: 'Returns',
    question: 'How do refunds work?',
    answer:
        'Refunds are issued to your original payment method within 5–7 '
        'business days after we receive the item.',
  ),
  FaqItem(
    group: 'Payment',
    question: 'Which payment methods are accepted?',
    answer:
        'Cash on Delivery, bKash, Nagad and all major credit and debit cards.',
  ),
  FaqItem(
    group: 'Account',
    question: 'How do I reset my password?',
    answer:
        'Tap “Forgot password?” on the sign-in screen and follow the link '
        'sent to your email.',
  ),
];

final mockNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'Flash Sale is live ⚡',
    body: 'Up to 30% off sarees, sportswear and fragrance — today only.',
    time: DateTime.now().subtract(const Duration(minutes: 25)),
    kind: 'promo',
  ),
  AppNotification(
    id: 'n2',
    title: 'Your order has shipped',
    body: 'Order #NV-20418 is on its way and arrives in 2 days.',
    time: DateTime.now().subtract(const Duration(hours: 3)),
    kind: 'order',
  ),
  AppNotification(
    id: 'n3',
    title: 'Price drop on your wishlist',
    body: 'Slim Fit Denim Pants is now ৳1,890.',
    time: DateTime.now().subtract(const Duration(days: 1)),
    kind: 'wishlist',
  ),
  AppNotification(
    id: 'n4',
    title: 'Welcome to NOVA Circle',
    body: 'Use code NOVA10 for 10% off your next order.',
    time: DateTime.now().subtract(const Duration(days: 4)),
    kind: 'account',
    read: true,
  ),
];

const mockCoupons = <String, String>{
  'SAVE10': '10% off your order · demo code',
  'NOVA10': '10% off your order',
  'WELCOME200': '৳200 off orders over ৳1,500',
  'FREESHIP': 'Free delivery on this order',
};
