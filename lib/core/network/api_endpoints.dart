final class ApiEndpoints {
  const ApiEndpoints._();

  // ================= AUTH =================
  static const String login = '/api/auth/login';
  static const String verifyLoginOtp = '/api/auth/login/verify';

  // ================= HOME =================
  static const String banners = '/api/home/banner';
  static const String categories = '/api/main/category';
  static const String products = '/api/getProducts';
  static const String productVariants = '/api/getProductVariants';
  static const String comboProducts = '/api/get-combo-products';
  static const String productDetails = '/api/productDetails';
  static const String wholesaleProducts = '/api/get-wholesale-products';
  static const String bestSelling = '/api/home/bestselling';
  static const String recentlyViewed = '/api/product/recently_viewed';
  static const String midBanners = '/api/home/mid_banner';
}
