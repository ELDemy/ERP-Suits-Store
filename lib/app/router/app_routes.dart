/// Centralized route paths, nested segments, and route names for GoRouter.
abstract final class AppRoutes {
  // Top-level routes
  static const home = '/';
  static const appointments = '/appointments';
  static const cashier = '/cashier';
  static const more = '/more';
  static const login = '/login';
  static const settingsRedirect = '/settings';

  // Full nested paths (for navigation and redirects)
  static const cashierProducts = '/cashier/products';
  static const settings = '/more/settings';
  static const inventory = '/more/inventory';
  static const playground = '/more/playground';
  static String productDetails(String code) => '/products/$code';

  // Relative child segments (for nested GoRoute.path declarations)
  static const productSegment = 'products/:$productCodeParam';
  static const cashierProductsSegment = 'products';
  static const settingsSegment = 'settings';
  static const inventorySegment = 'inventory';
  static const playgroundSegment = 'playground';

  // Route names and path parameters
  static const productName = 'product';
  static const productCodeParam = 'code';
  static const settingsName = 'settings';
  static const inventoryName = 'inventory';
  static const playgroundName = 'playground';
  static const loginName = 'login';
}

