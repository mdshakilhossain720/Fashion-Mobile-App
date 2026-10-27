import '../../data/models/category.dart';
import '../../data/repositories/product_repository.dart';

/// Central route paths so screens never hard-code strings.
abstract final class Routes {
  static const splash = '/splash';

  // Shell tabs
  static const home = '/';
  static const categories = '/categories';
  static const wishlist = '/wishlist';
  static const cart = '/cart';
  static const profile = '/profile';

  // Nested under tabs (rendered on the root navigator)
  static const checkout = '/cart/checkout';
  static String orderSuccess(String orderId) => '/cart/success/$orderId';
  static const editProfile = '/profile/edit';
  static const orders = '/profile/orders';
  static String order(String id) => '/profile/orders/$id';

  // Full-screen routes
  static const shop = '/shop';
  static String section(ProductSection s) => '/shop?section=${s.name}';
  static String collection(CategoryId id) => '/collection/${id.name}';
  static String product(String id) => '/product/$id';
  static const search = '/search';
  static const login = '/login';
  static const signup = '/signup';
  static const blog = '/blog';
  static String blogPost(String id) => '/blog/$id';
  static const contact = '/contact';
  static const faq = '/faq';
  static const about = '/about';
  static const notifications = '/notifications';
  static const support = '/support';
}
