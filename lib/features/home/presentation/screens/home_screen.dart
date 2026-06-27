import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../models/product.dart';
import '../../../../data/services/mock_api_service.dart';
import '../../../../core/widgets/custom_image.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../cart/providers/cart_provider.dart';
import '../../providers/home_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_section.dart';
import '../widgets/product_section.dart';
import '../widgets/offer_section.dart';
import '../widgets/product_card.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {

  // GlobalKeys to enable scroll navigation shortcuts from the header
  final GlobalKey _retailKey = GlobalKey();
  final GlobalKey _wholesaleKey = GlobalKey();
  final GlobalKey _combosKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  void _scrollToSection(GlobalKey key) {
    // If search/filter is active, go back to 'all' dashboard first
    final homeState = ref.read(homeProvider);
    if (homeState.selectedCategoryId != 'all' ||
        homeState.searchQuery.isNotEmpty) {
      ref.read(homeProvider.notifier).clearSearch();
      ref.read(homeProvider.notifier).selectCategory('all');
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(homeTabProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(currentIndex),
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          ref.read(homeTabProvider.notifier).state = index;
        },
      ),
    );
  }

  Widget _buildBody(int currentIndex) {
    switch (currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildFavoritesTab();
      case 2:
        return _buildCartTab();
      case 3:
        return _buildNotificationsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  // ==================== HOME TAB ====================
  Widget _buildHomeTab() {
    final homeState = ref.watch(homeProvider);

    if (homeState.isLoading) {
      return _buildShimmerLoading();
    }

    final isFilteredMode =
        homeState.selectedCategoryId != 'all' ||
        homeState.searchQuery.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => ref.read(homeProvider.notifier).loadHomeData(),
        color: AppColors.primaryGreen,
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                onRetailTap: () => _scrollToSection(_retailKey),
                onWholesaleTap: () => _scrollToSection(_wholesaleKey),
                onCombosTap: () => _scrollToSection(_combosKey),
              ),
              const HomeSearchBar(),
              const CategorySection(),
              const SizedBox(height: AppSpacing.s),
              
              isFilteredMode
                  ? _buildFilteredProductsView()
                  : _buildDashboardView(homeState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardView(HomeState homeState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BannerCarousel(banners: homeState.banners),
        const SizedBox(height: AppSpacing.s),

        // Retail section
        KeyedSubtree(
          key: _retailKey,
          child: ProductSection(
            title: 'Retail Products',
            products: homeState.retailProducts,
            isHorizontal: true,
          ),
        ),

        // Wholesale section
        KeyedSubtree(
          key: _wholesaleKey,
          child: ProductSection(
            title: 'Wholesale Products',
            products: homeState.wholesaleProducts,
            isHorizontal: true,
          ),
        ),

        // Combo section
        KeyedSubtree(
          key: _combosKey,
          child: ProductSection(
            title: 'Combo Products',
            products: homeState.comboProducts,
            isHorizontal: true,
          ),
        ),

        // Offers Horizontal scrolling
        OfferSection(offers: homeState.offers),

        // Best Selling
        ProductSection(
          title: 'Best Selling',
          products: homeState.bestSelling,
          isHorizontal: true,
        ),

        // Recently Viewed
        ProductSection(
          title: 'Recently Viewed',
          products: homeState.recentlyViewed,
          isHorizontal: true,
        ),
        const SizedBox(height: AppSpacing.xxl + 20),
      ],
    );
  }

  Widget _buildFilteredProductsView() {
    final filteredProducts = ref.watch(filteredProductsProvider);
    final homeState = ref.watch(homeProvider);

    String title = 'Filtered Products';
    if (homeState.searchQuery.isNotEmpty) {
      title = 'Search Results for "${homeState.searchQuery}"';
    } else if (homeState.selectedCategoryId != 'all') {
      final category = homeState.categories.firstWhere(
        (c) => c.maincategoryId == homeState.selectedCategoryId,
      );
      title = '${category.category} Category';
    }

    if (filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 64, color: AppColors.textGrey),
              const SizedBox(height: AppSpacing.m),
              Text(
                'No products found',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: AppColors.textDark),
              ),
              const SizedBox(height: AppSpacing.s),
              const Text(
                'Try checking your spelling or selecting a different category',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.l),
              ElevatedButton(
                onPressed: () {
                  ref.read(homeProvider.notifier).clearSearch();
                  ref.read(homeProvider.notifier).selectCategory('all');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderSmall,
                  ),
                ),
                child: const Text('Reset Filters'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.m,
              mainAxisSpacing: AppSpacing.m,
              childAspectRatio: 0.74,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              return ProductCard(product: filteredProducts[index]);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            bottom: false,
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.s,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(width: 80, height: 28, color: Colors.white),
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppSpacing.borderSmall,
                ),
              ),
            ),
          ),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              child: Container(
                height: 125,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppSpacing.borderLarge,
                ),
              ),
            ),
          ),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.l,
                    vertical: AppSpacing.s,
                  ),
                  child: Container(width: 100, height: 16, color: Colors.white),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.l,
                    ),
                    itemCount: 4,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Container(
                        width: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppSpacing.borderSmall,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.m,
                  mainAxisSpacing: AppSpacing.m,
                  childAspectRatio: 0.74,
                ),
                itemCount: 4,
                itemBuilder: (context, index) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppSpacing.borderMedium,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== FAVORITES TAB ====================
  Widget _buildFavoritesTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favourites',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite, size: 64, color: AppColors.accentYellow),
            const SizedBox(height: AppSpacing.m),
            const Text(
              'Your favourite products',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            const Text(
              'Tap the heart icon on any product to save it here',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: AppSpacing.l),
            ElevatedButton(
              onPressed: () => ref.read(homeTabProvider.notifier).state = 0,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderSmall,
                ),
              ),
              child: const Text('Explore Products'),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== CART TAB ====================
  Widget _buildCartTab() {
    final cart = ref.watch(cartProvider);
    final homeState = ref.watch(homeProvider);
    final allProducts = homeState.allProducts;

    final cartItems = <Product, int>{};
    double subtotal = 0.0;

    cart.forEach((prodId, qty) {
      final idVal = int.tryParse(prodId) ?? 0;
      Product? product;

      if (idVal == 101 || idVal == 102) {
        final parent = allProducts.firstWhere(
          (p) => p.productId == 'PRDT0002',
          orElse: () => MockApiService.allProducts.firstWhere((p) => p.productId == 'PRDT0002'),
        );
        product = Product(
          id: idVal,
          productId: 'PRDT0002',
          product: 'Apple (${idVal == 101 ? '500g' : '1 Kg'})',
          image: parent.image,
          sellingPrice: idVal == 101 ? '55.00' : '100.00',
          sellingBasePrice: idVal == 101 ? '60.00' : '110.00',
          sellingDiscount: idVal == 101 ? '5.00' : '10.00',
          sellingDiscountType: 'fixed',
          productDiscountPercentage: 0.0,
          type: 'Individual',
          variantCount: 0,
          productSubName: idVal == 101 ? '500g' : '1 Kg',
          availableStock: idVal == 101 ? 20 : 18,
          status: 1,
          categoryId: parent.categoryId,
        );
      } else if (idVal == 201 || idVal == 202) {
        final parent = allProducts.firstWhere(
          (p) => p.productId == 'PRDT0007',
          orElse: () => MockApiService.allProducts.firstWhere((p) => p.productId == 'PRDT0007'),
        );
        product = Product(
          id: idVal,
          productId: 'PRDT0007',
          product: 'Grapes (${idVal == 201 ? 'Pack of 1' : 'Pack of 2'})',
          image: parent.image,
          sellingPrice: idVal == 201 ? '44.00' : '80.00',
          sellingBasePrice: idVal == 201 ? '50.00' : '95.00',
          sellingDiscount: idVal == 201 ? '6.00' : '15.00',
          sellingDiscountType: 'fixed',
          productDiscountPercentage: 0.0,
          type: 'Individual',
          variantCount: 0,
          productSubName: idVal == 201 ? 'Pack of 1' : 'Pack of 2',
          availableStock: idVal == 201 ? 15 : 23,
          status: 1,
          categoryId: parent.categoryId,
        );
      } else if (idVal == 301 || idVal == 302) {
        final parent = allProducts.firstWhere(
          (p) => p.productId == 'PRDT0011',
          orElse: () => MockApiService.allProducts.firstWhere((p) => p.productId == 'PRDT0011'),
        );
        product = Product(
          id: idVal,
          productId: 'PRDT0011',
          product: 'PrdACTest (${idVal == 301 ? 'Full Sleeve' : 'Short Sleeve'})',
          image: parent.image,
          sellingPrice: idVal == 301 ? '1499.40' : '1399.40',
          sellingBasePrice: idVal == 301 ? '1500.00' : '1400.00',
          sellingDiscount: '2.00',
          sellingDiscountType: 'percentage',
          productDiscountPercentage: 0.0,
          type: 'Individual',
          variantCount: 0,
          productSubName: idVal == 301 ? 'Full Sleeve' : 'Short Sleeve',
          availableStock: idVal == 301 ? 80 : 84,
          status: 1,
          categoryId: parent.categoryId,
        );
      } else {
        try {
          product = allProducts.firstWhere((p) => p.id == idVal);
        } catch (_) {
          try {
            product = homeState.comboProducts.firstWhere((p) => p.id == idVal);
          } catch (_) {
            try {
              product = homeState.wholesaleProducts.firstWhere((p) => p.id == idVal);
            } catch (_) {
              try {
                product = homeState.bestSelling.firstWhere((p) => p.id == idVal);
              } catch (_) {
                try {
                  product = homeState.recentlyViewed.firstWhere((p) => p.id == idVal);
                } catch (_) {
                  try {
                    product = MockApiService.allProducts.firstWhere((p) => p.id == idVal);
                  } catch (_) {}
                }
              }
            }
          }
        }
      }

      if (product != null) {
        cartItems[product] = qty;
        subtotal += product.discountedPrice * qty;
      }
    });

    if (cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'My Cart',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.white,
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: AppColors.textGrey,
              ),
              const SizedBox(height: AppSpacing.m),
              const Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              const Text(
                'Add items to your cart to checkout',
                style: TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: AppSpacing.l),
              ElevatedButton(
                onPressed: () => ref.read(homeTabProvider.notifier).state = 0,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderSmall,
                  ),
                ),
                child: const Text('Shop Now'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => ref.read(cartProvider.notifier).clearCart(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.l),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final product = cartItems.keys.elementAt(index);
                final qty = cartItems[product]!;

                return Card(
                  color: AppColors.white,
                  margin: const EdgeInsets.only(bottom: AppSpacing.m),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderMedium,
                    side: const BorderSide(color: AppColors.border, width: 0.8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s),
                    child: Row(
                      children: [
                        // Image
                        CustomImage(
                          imageUrl: product.imageUrl,
                          width: 60,
                          height: 60,
                          fit: BoxFit.contain,
                          borderRadius: AppSpacing.radiusSmall,
                        ),
                        const SizedBox(width: AppSpacing.m),

                        // Title / Price
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              if (product.unit.isNotEmpty)
                                Text(
                                  product.unit,
                                  style: const TextStyle(
                                    color: AppColors.textGrey,
                                    fontSize: 11,
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${product.discountedPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Quantity selector
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                color: AppColors.primaryGreen,
                              ),
                              onPressed: () => ref
                                  .read(cartProvider.notifier)
                                  .removeFromCart(product),
                            ),
                            Text(
                              '$qty',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primaryGreen,
                              ),
                              onPressed: () => ref
                                  .read(cartProvider.notifier)
                                  .addToCart(product),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Total & Checkout
          Container(
            padding: const EdgeInsets.all(AppSpacing.l),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Amount',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '₹${subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.m),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Checkout feature coming soon!'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.borderMedium,
                        ),
                      ),
                      child: const Text(
                        'Proceed to Checkout',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== NOTIFICATIONS TAB ====================
  Widget _buildNotificationsTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: [
          _NotificationItem(
            title: '40% OFF Special Banner!',
            description:
                'Check out today\'s flash sale on fresh organic vegetables.',
            time: '10 min ago',
            icon: Icons.eco,
            color: AppColors.primaryGreen,
          ),
          _NotificationItem(
            title: 'Welcome to M-Mart!',
            description:
                'Start shopping for fresh retail and wholesale items directly from home.',
            time: '1 hour ago',
            icon: Icons.celebration,
            color: AppColors.accentYellow,
          ),
        ],
      ),
    );
  }

  // ==================== PROFILE TAB ====================
  Widget _buildProfileTab() {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final name = user?.name ?? 'User';
    final phone = user?.primaryNumber ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.white,
        centerTitle: true,
      ),
      body: ListView(
        children: [
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.lightGreen,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    if (phone.isNotEmpty)
                      Text(
                        '+91 $phone',
                        style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          _ProfileOption(
            icon: Icons.shopping_bag_outlined,
            title: 'My Orders',
            onTap: () {},
          ),
          _ProfileOption(
            icon: Icons.location_on_outlined,
            title: 'Delivery Addresses',
            onTap: () {},
          ),
          _ProfileOption(
            icon: Icons.payment_outlined,
            title: 'Payment Methods',
            onTap: () {},
          ),
          _ProfileOption(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {},
          ),
          _ProfileOption(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}

// Helper Widgets
class _NotificationItem extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final Color color;

  const _NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderMedium,
        side: const BorderSide(color: AppColors.border, width: 0.8),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      margin: const EdgeInsets.only(bottom: 1.5),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryGreen),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
        onTap: onTap,
      ),
    );
  }
}
