import 'package:flutter/painting.dart';

import '../models/category.dart';
import '../models/product.dart';
import 'mock_images.dart';

abstract final class _C {
  static const black = ProductColor('Black', Color(0xFF1C1C1C));
  static const white = ProductColor('White', Color(0xFFF5F5F2));
  static const beige = ProductColor('Beige', Color(0xFFD8C6A8));
  static const navy = ProductColor('Navy', Color(0xFF26324A));
  static const olive = ProductColor('Olive', Color(0xFF6B6B45));
  static const sky = ProductColor('Sky Blue', Color(0xFF9DB9D5));
  static const denim = ProductColor('Indigo', Color(0xFF3B4E6E));
  static const maroon = ProductColor('Maroon', Color(0xFF6E2232));
  static const emerald = ProductColor('Emerald', Color(0xFF1F6B52));
  static const gold = ProductColor('Gold', Color(0xFFC6A77D));
  static const blush = ProductColor('Blush', Color(0xFFE6C4BE));
  static const grey = ProductColor('Grey', Color(0xFF9A9A9A));
  static const terracotta = ProductColor('Terracotta', Color(0xFFB8613F));
  static const sand = ProductColor('Sand', Color(0xFFCDB89A));
}

const _apparel = ['S', 'M', 'L', 'XL', 'XXL'];
const _waist = ['28', '30', '32', '34', '36'];
const _kids = ['2-3Y', '4-5Y', '6-7Y', '8-9Y'];

final mockProducts = <Product>[
  Product(
    id: 'p01',
    name: 'Classic Oversized T-Shirt',
    category: CategoryId.men,
    type: 'T-Shirts',
    imageUrl: unsplash('1521572163474-6864f9cf17ab'),
    gallery: [
      unsplash('1503342217505-b0a15ec3261c'),
      unsplash('1576566588028-4147f3842f27'),
    ],
    price: 790,
    originalPrice: 990,
    rating: 4.7,
    reviewCount: 312,
    availableSizes: _apparel,
    availableColors: [_C.white, _C.black, _C.beige, _C.olive],
    isBestSeller: true,
    isFlashSale: true,
    isTrending: true,
    soldPercent: 72,
    description:
        'A relaxed, dropped-shoulder tee cut from 220 GSM combed cotton. '
        'Heavyweight enough to hold its shape, soft enough to live in — the '
        'foundation of every effortless outfit.',
    highlights: [
      '100% combed cotton, 220 GSM',
      'Oversized relaxed fit',
      'Pre-shrunk, colourfast',
    ],
  ),
  Product(
    id: 'p02',
    name: 'Premium Cotton Shirt',
    category: CategoryId.pantsShirts,
    type: 'Shirts',
    imageUrl: unsplash('1596755094514-f87e34085b2c'),
    gallery: [
      unsplash('1602810318383-e386cc2a3ccf'),
      unsplash('1490114538077-0a7f8cb49891'),
    ],
    price: 1490,
    rating: 4.8,
    reviewCount: 204,
    availableSizes: _apparel,
    availableColors: [_C.white, _C.sky, _C.navy],
    isBestSeller: true,
    description:
        'Crafted from long-staple Egyptian cotton with a subtle sheen. A '
        'tailored silhouette, mother-of-pearl buttons and a soft spread '
        'collar make it as right for the office as it is for dinner.',
    highlights: [
      'Egyptian cotton poplin',
      'Tailored fit',
      'Mother-of-pearl buttons',
    ],
  ),
  Product(
    id: 'p03',
    name: "Women's Elegant Saree",
    category: CategoryId.saree,
    type: 'Silk Sarees',
    imageUrl: unsplash('1610030469983-98e550d6193c'),
    gallery: [
      unsplash('1617114919297-3c8ddb01f599'),
      unsplash('1612336307429-8a898d10e223'),
    ],
    price: 2490,
    originalPrice: 3190,
    rating: 4.9,
    reviewCount: 158,
    availableColors: [_C.maroon, _C.emerald, _C.gold],
    isBestSeller: true,
    isFlashSale: true,
    isTrending: true,
    stock: 4,
    soldPercent: 86,
    description:
        'A fluid half-silk saree with a hand-finished zari border, woven by '
        'artisans in Tangail. Comes with an unstitched matching blouse piece.',
    highlights: [
      'Half-silk with zari border',
      '6.3m incl. blouse piece',
      'Dry clean only',
    ],
  ),
  Product(
    id: 'p04',
    name: 'Slim Fit Denim Pants',
    category: CategoryId.pantsShirts,
    type: 'Pants',
    imageUrl: unsplash('1542272604-787c3835535d'),
    gallery: [unsplash('1541099649105-f69ad21f3246')],
    price: 1890,
    originalPrice: 2290,
    rating: 4.6,
    reviewCount: 241,
    availableSizes: _waist,
    availableColors: [_C.denim, _C.black],
    isFlashSale: true,
    soldPercent: 58,
    description:
        'Stretch selvedge-look denim with a modern slim taper. Two percent '
        'elastane keeps it comfortable from morning commute to late dinners.',
    highlights: ['98% cotton, 2% elastane', 'Slim tapered leg', 'Mid-rise'],
  ),
  Product(
    id: 'p05',
    name: "Kids' Casual Outfit",
    category: CategoryId.kids,
    type: 'Sets',
    imageUrl: unsplash('1519238263530-99bdd11df2ea'),
    gallery: [unsplash('1503944583220-79d8926ad5e2')],
    price: 990,
    rating: 4.7,
    reviewCount: 96,
    availableSizes: _kids,
    availableColors: [_C.sky, _C.beige],
    isNew: true,
    description:
        'A breathable two-piece set in brushed cotton jersey with a '
        'comfortable elastic waist — made for running, climbing and napping.',
    highlights: [
      'Brushed cotton jersey',
      'Tag-free comfort',
      'Machine washable',
    ],
  ),
  Product(
    id: 'p06',
    name: 'Performance Sportswear',
    category: CategoryId.sport,
    type: 'Activewear',
    imageUrl: unsplash('1517836357463-d25dfeac3438'),
    gallery: [unsplash('1571019613454-1cb2f99b2d8b')],
    price: 1290,
    originalPrice: 1590,
    rating: 4.5,
    reviewCount: 133,
    availableSizes: _apparel,
    availableColors: [_C.black, _C.grey, _C.navy],
    isTrending: true,
    isFlashSale: true,
    soldPercent: 44,
    description:
        'Quick-dry training top with four-way stretch and laser-cut '
        'ventilation zones. Light on skin, serious on performance.',
    highlights: ['Quick-dry fabric', 'Four-way stretch', 'Anti-odour finish'],
  ),
  Product(
    id: 'p07',
    name: 'Premium Attar 12ml',
    category: CategoryId.attar,
    type: 'Attar',
    imageUrl: unsplash('1541643600914-78b084683601'),
    gallery: [unsplash('1594633312681-425c7b97ccd1')],
    price: 650,
    rating: 4.8,
    reviewCount: 389,
    availableSizes: ['6ml', '12ml'],
    isBestSeller: true,
    description:
        'An alcohol-free oil blend of Cambodian oud, rose and soft amber. '
        'A few dabs last all day and deepen beautifully on the skin.',
    highlights: ['Alcohol-free', 'Notes: oud, rose, amber', 'Lasts 10+ hours'],
  ),
  Product(
    id: 'p08',
    name: 'Travel Backpack',
    category: CategoryId.travel,
    type: 'Bags',
    imageUrl: unsplash('1553062407-98eeb64c6a62'),
    gallery: [unsplash('1622560480605-d83c853bc5c3')],
    price: 1850,
    rating: 4.6,
    reviewCount: 117,
    availableColors: [_C.black, _C.olive, _C.sand],
    isNew: true,
    isTrending: true,
    description:
        'A water-resistant 24L backpack with a padded 15" laptop sleeve, '
        'hidden passport pocket and luggage pass-through strap.',
    highlights: ['24L capacity', 'Water-resistant shell', 'Fits 15" laptop'],
  ),
  Product(
    id: 'p09',
    name: 'Minimalist Home Cushion Set',
    category: CategoryId.home,
    type: 'Cushions',
    imageUrl: unsplash('1584100936595-c0654b55a2e2'),
    gallery: [unsplash('1555041469-a586c61ea9bc')],
    price: 890,
    originalPrice: 1190,
    rating: 4.4,
    reviewCount: 64,
    availableColors: [_C.beige, _C.terracotta, _C.grey],
    isFlashSale: true,
    soldPercent: 63,
    description:
        'A set of two textured cotton-linen cushion covers with hidden '
        'zips. Inserts included. Calm neutrals that work in any room.',
    highlights: [
      'Set of 2, 45 × 45 cm',
      'Cotton-linen blend',
      'Inserts included',
    ],
  ),
  Product(
    id: 'p10',
    name: "Women's Casual Dress",
    category: CategoryId.women,
    type: 'Dresses',
    imageUrl: unsplash('1595777457583-95e059d581b8'),
    gallery: [unsplash('1515372039744-b8f02a3ae446')],
    price: 1990,
    rating: 4.7,
    reviewCount: 178,
    availableSizes: ['XS', 'S', 'M', 'L', 'XL'],
    availableColors: [_C.blush, _C.black, _C.beige],
    isNew: true,
    isTrending: true,
    description:
        'A floaty midi dress in breathable viscose with a softly gathered '
        'waist and adjustable straps. Dress it up or down.',
    highlights: ['Breathable viscose', 'Midi length', 'Adjustable straps'],
  ),
  Product(
    id: 'p11',
    name: "Men's Polo Shirt",
    category: CategoryId.men,
    type: 'Polos',
    imageUrl: unsplash('1586790170083-2f9ceadc732d'),
    price: 1190,
    rating: 4.5,
    reviewCount: 142,
    availableSizes: _apparel,
    availableColors: [_C.navy, _C.white, _C.olive],
    isBestSeller: true,
    description:
        'Piqué-knit polo with a ribbed collar and a clean two-button '
        'placket. A smart-casual staple that only gets better with wear.',
    highlights: ['Cotton piqué', 'Regular fit', 'Ribbed collar & cuffs'],
  ),
  Product(
    id: 'p12',
    name: 'Luxury Fragrance Gift Set',
    category: CategoryId.attar,
    type: 'Perfume',
    imageUrl: unsplash('1592945403244-b3fbafd7f539'),
    gallery: [unsplash('1523293182086-7651a899d37f')],
    price: 1590,
    originalPrice: 1990,
    rating: 4.9,
    reviewCount: 87,
    isNew: true,
    isFlashSale: true,
    stock: 3,
    soldPercent: 91,
    description:
        'Three signature eau de parfums in 15ml travel sizes — Noir Oud, '
        'White Musk and Saffron Rose — presented in a keepsake box.',
    highlights: ['3 × 15ml EDP', 'Keepsake gift box', 'Perfect for gifting'],
  ),
  // Extended catalogue so every collection has depth.
  Product(
    id: 'p13',
    name: 'Linen Blend Kurta',
    category: CategoryId.men,
    type: 'Kurtas',
    imageUrl: unsplash('1597983073493-88cd35cf93b0'),
    price: 1690,
    rating: 4.6,
    reviewCount: 73,
    availableSizes: _apparel,
    availableColors: [_C.white, _C.sand],
    isNew: true,
    description:
        'An airy linen-cotton kurta with a mandarin collar and side slits. '
        'Cool, crisp and made for warm evenings and festive days.',
    highlights: ['Linen-cotton blend', 'Mandarin collar', 'Regular fit'],
  ),
  Product(
    id: 'p14',
    name: 'Jamdani Weave Saree',
    category: CategoryId.saree,
    type: 'Jamdani',
    imageUrl: unsplash('1617114919297-3c8ddb01f599'),
    gallery: [unsplash('1610030469983-98e550d6193c')],
    price: 4890,
    rating: 4.9,
    reviewCount: 52,
    availableColors: [_C.white, _C.gold],
    isBestSeller: true,
    stock: 5,
    description:
        'A handloom Dhakai Jamdani with delicate motifs woven directly into '
        'the fabric. Each piece takes weeks to complete and is truly unique.',
    highlights: ['Handloom Dhakai Jamdani', 'Woven motifs', 'Dry clean only'],
  ),
  Product(
    id: 'p15',
    name: 'Wide-Leg Tailored Trousers',
    category: CategoryId.women,
    type: 'Trousers',
    imageUrl: unsplash('1539109136881-3be0616acf4b'),
    price: 1590,
    originalPrice: 1890,
    rating: 4.5,
    reviewCount: 88,
    availableSizes: ['XS', 'S', 'M', 'L', 'XL'],
    availableColors: [_C.beige, _C.black],
    description:
        'High-rise trousers with a fluid wide leg and pressed front crease. '
        'Pairs with everything from tees to blazers.',
    highlights: ['High-rise', 'Pressed crease', 'Side pockets'],
  ),
  Product(
    id: 'p16',
    name: "Kids' Everyday Hoodie",
    category: CategoryId.kids,
    type: 'Hoodies',
    imageUrl: unsplash('1556905055-8f358a7a47b2'),
    price: 1150,
    rating: 4.6,
    reviewCount: 49,
    availableSizes: _kids,
    availableColors: [_C.grey, _C.navy],
    isTrending: true,
    description:
        'A cosy fleece-back hoodie with a kangaroo pocket and reinforced '
        'cuffs that keep up with busy days.',
    highlights: ['Fleece-back cotton', 'Kangaroo pocket', 'Reinforced cuffs'],
  ),
  Product(
    id: 'p17',
    name: 'Stride Running Shoes',
    category: CategoryId.sport,
    type: 'Footwear',
    imageUrl: unsplash('1542291026-7eec264c27ff'),
    gallery: [unsplash('1600185365926-3a2ce3cdb9eb')],
    price: 2990,
    originalPrice: 3590,
    rating: 4.7,
    reviewCount: 201,
    availableSizes: ['39', '40', '41', '42', '43', '44'],
    availableColors: [_C.terracotta, _C.white],
    isBestSeller: true,
    description:
        'Responsive foam cushioning with a breathable engineered mesh upper '
        'for daily miles and weekend long runs.',
    highlights: ['Responsive foam', 'Engineered mesh', 'Rubber outsole'],
  ),
  Product(
    id: 'p18',
    name: 'Flex Yoga Leggings',
    category: CategoryId.sport,
    type: 'Activewear',
    imageUrl: unsplash('1506629082955-511b1aa562c8'),
    price: 1090,
    rating: 4.6,
    reviewCount: 156,
    availableSizes: ['XS', 'S', 'M', 'L', 'XL'],
    availableColors: [_C.black, _C.olive, _C.blush],
    isNew: true,
    description:
        'Buttery-soft high-waist leggings with a hidden waistband pocket '
        'and squat-proof opacity.',
    highlights: ['High-waist', 'Squat-proof', 'Hidden pocket'],
  ),
  Product(
    id: 'p19',
    name: 'Ceramic Vase Duo',
    category: CategoryId.home,
    type: 'Decor',
    imageUrl: unsplash('1581044777550-4cfa60707c03'),
    price: 1250,
    rating: 4.8,
    reviewCount: 41,
    availableColors: [_C.white, _C.sand],
    isNew: true,
    description:
        'Two hand-glazed stoneware vases in complementary silhouettes. '
        'Beautiful with dried stems or on their own.',
    highlights: ['Hand-glazed stoneware', 'Set of 2', 'Watertight'],
  ),
  Product(
    id: 'p20',
    name: 'Cotton Waffle Throw',
    category: CategoryId.home,
    type: 'Throws',
    imageUrl: unsplash('1601924994987-69e26d50dc26'),
    price: 1450,
    rating: 4.5,
    reviewCount: 38,
    availableColors: [_C.beige, _C.grey],
    description:
        'A breathable waffle-weave throw in stonewashed cotton, finished '
        'with soft tassels. 130 × 170 cm.',
    highlights: ['Stonewashed cotton', '130 × 170 cm', 'Machine washable'],
  ),
  Product(
    id: 'p21',
    name: 'Weekender Duffel Bag',
    category: CategoryId.travel,
    type: 'Bags',
    imageUrl: unsplash('1590874103328-eac38a683ce7'),
    price: 2290,
    originalPrice: 2790,
    rating: 4.7,
    reviewCount: 58,
    availableColors: [_C.sand, _C.black],
    isBestSeller: true,
    description:
        'A structured canvas duffel with vegan-leather trims, a shoe '
        'compartment and a detachable shoulder strap. Fits cabin limits.',
    highlights: ['Waxed canvas', 'Shoe compartment', 'Cabin-size friendly'],
  ),
  Product(
    id: 'p22',
    name: 'Travel Organizer Pouch',
    category: CategoryId.travel,
    type: 'Accessories',
    imageUrl: unsplash('1503220317375-aaad61436b1b'),
    price: 590,
    rating: 4.4,
    reviewCount: 92,
    availableColors: [_C.olive, _C.black],
    description:
        'Keep cables, cards and essentials sorted with elastic loops and '
        'zip compartments. Slips easily into any bag.',
    highlights: ['Multiple compartments', 'Water-repellent', 'Compact'],
  ),
  Product(
    id: 'p23',
    name: 'Stretch Chino Pants',
    category: CategoryId.pantsShirts,
    type: 'Pants',
    imageUrl: unsplash('1473966968600-fa801b869a1a'),
    price: 1390,
    rating: 4.5,
    reviewCount: 119,
    availableSizes: _waist,
    availableColors: [_C.sand, _C.navy, _C.olive],
    isTrending: true,
    description:
        'Smart, soft chinos with a hint of stretch and a clean slim-straight '
        'leg. The weekday trouser you will reach for most.',
    highlights: [
      'Cotton twill with stretch',
      'Slim-straight leg',
      'Wrinkle-resistant',
    ],
  ),
  Product(
    id: 'p24',
    name: 'Oud Royale Attar 6ml',
    category: CategoryId.attar,
    type: 'Attar',
    imageUrl: unsplash('1585386959984-a4155224a1ad'),
    gallery: [unsplash('1617331721458-bd3bd3f9c7f8')],
    price: 890,
    rating: 4.8,
    reviewCount: 143,
    availableSizes: ['6ml'],
    isTrending: true,
    description:
        'A rich, resinous oud with smoky saffron and a whisper of sandalwood. '
        'Concentrated and long-lasting.',
    highlights: [
      'Pure oil concentrate',
      'Notes: oud, saffron, sandalwood',
      'Alcohol-free',
    ],
  ),
];
