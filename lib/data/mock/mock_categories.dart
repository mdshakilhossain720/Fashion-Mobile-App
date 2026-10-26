import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/category.dart';
import 'mock_images.dart';

final mockCategories = <Category>[
  Category(
    id: CategoryId.men,
    name: 'Men',
    label: 'Men',
    tagline: 'Sharp essentials for every day',
    imageUrl: unsplash('1617137968427-85924c800a22'),
    icon: LucideIcons.user,
  ),
  Category(
    id: CategoryId.women,
    name: 'Women',
    label: 'Women',
    tagline: 'Effortless pieces, elevated',
    imageUrl: unsplash('1529139574466-a303027c1d8b'),
    icon: LucideIcons.sparkles,
  ),
  Category(
    id: CategoryId.kids,
    name: 'Kids',
    label: 'Kids',
    tagline: 'Soft, playful and made to move',
    imageUrl: unsplash('1503944583220-79d8926ad5e2'),
    icon: LucideIcons.smile,
  ),
  Category(
    id: CategoryId.sport,
    name: 'Sportswear',
    label: 'Sport',
    tagline: 'Performance meets style',
    imageUrl: unsplash('1571019613454-1cb2f99b2d8b'),
    icon: LucideIcons.dumbbell,
  ),
  Category(
    id: CategoryId.home,
    name: 'Home & Living',
    label: 'Home',
    tagline: 'Calm, curated interiors',
    imageUrl: unsplash('1555041469-a586c61ea9bc'),
    icon: LucideIcons.sofa,
  ),
  Category(
    id: CategoryId.travel,
    name: 'Travel',
    label: 'Travel',
    tagline: 'Pack light, travel well',
    imageUrl: unsplash('1488646953014-85cb44e25828'),
    icon: LucideIcons.plane,
  ),
  Category(
    id: CategoryId.saree,
    name: 'Saree Collection',
    label: 'Saree',
    tagline: 'Heritage weaves, modern grace',
    imageUrl: unsplash('1610030469983-98e550d6193c'),
    icon: LucideIcons.flower2,
  ),
  Category(
    id: CategoryId.pantsShirts,
    name: 'Pants & Shirts',
    label: 'Pants & Shirts',
    tagline: 'Tailored fits, all-day comfort',
    imageUrl: unsplash('1602810318383-e386cc2a3ccf'),
    icon: LucideIcons.shirt,
  ),
  Category(
    id: CategoryId.attar,
    name: 'Attar & Perfumes',
    label: 'Attar',
    tagline: 'Scents that linger beautifully',
    imageUrl: unsplash('1592945403244-b3fbafd7f539'),
    icon: LucideIcons.droplet,
  ),
];
