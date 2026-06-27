import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/banner_model.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../repository/home_repository.dart';

class HomeState {
  final bool isLoading;
  final String selectedCategoryId;
  final String searchQuery;
  final List<Category> categories;
  final List<BannerModel> banners;
  final List<BannerModel> offers;
  final List<Product> retailProducts;
  final List<Product> wholesaleProducts;
  final List<Product> comboProducts;
  final List<Product> bestSelling;
  final List<Product> recentlyViewed;
  final List<Product> allProducts;

  const HomeState({
    required this.isLoading,
    required this.selectedCategoryId,
    required this.searchQuery,
    required this.categories,
    required this.banners,
    required this.offers,
    required this.retailProducts,
    required this.wholesaleProducts,
    required this.comboProducts,
    required this.bestSelling,
    required this.recentlyViewed,
    required this.allProducts,
  });

  HomeState copyWith({
    bool? isLoading,
    String? selectedCategoryId,
    String? searchQuery,
    List<Category>? categories,
    List<BannerModel>? banners,
    List<BannerModel>? offers,
    List<Product>? retailProducts,
    List<Product>? wholesaleProducts,
    List<Product>? comboProducts,
    List<Product>? bestSelling,
    List<Product>? recentlyViewed,
    List<Product>? allProducts,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      categories: categories ?? this.categories,
      banners: banners ?? this.banners,
      offers: offers ?? this.offers,
      retailProducts: retailProducts ?? this.retailProducts,
      wholesaleProducts: wholesaleProducts ?? this.wholesaleProducts,
      comboProducts: comboProducts ?? this.comboProducts,
      bestSelling: bestSelling ?? this.bestSelling,
      recentlyViewed: recentlyViewed ?? this.recentlyViewed,
      allProducts: allProducts ?? this.allProducts,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final HomeRepository _repository;

  HomeNotifier(this._repository)
      : super(const HomeState(
          isLoading: true,
          selectedCategoryId: 'all',
          searchQuery: '',
          categories: [],
          banners: [],
          offers: [],
          retailProducts: [],
          wholesaleProducts: [],
          comboProducts: [],
          bestSelling: [],
          recentlyViewed: [],
          allProducts: [],
        )) {
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    state = state.copyWith(isLoading: true);
    // Simulate network delay for premium shimmer loader demo
    await Future.delayed(const Duration(milliseconds: 800));

    final categories = await _repository.getCategories();
    final banners = await _repository.getBanners();
    final offers = await _repository.getOffers();
    final allProducts = await _repository.getAllProducts();

    // Filter products into mockup sections
    final retail = allProducts.where((p) => p.id == 28 || p.id == 29 || p.id == 33 || p.id == 34 || p.id == 37).toList();
    final wholesale = await _repository.getWholesaleProducts();
    final combo = await _repository.getComboProducts();
    final bestSelling = await _repository.getBestSelling();
    final recentlyViewed = await _repository.getRecentlyViewed();

    state = HomeState(
      isLoading: false,
      selectedCategoryId: state.selectedCategoryId,
      searchQuery: state.searchQuery,
      categories: categories,
      banners: banners,
      offers: offers,
      retailProducts: retail,
      wholesaleProducts: wholesale,
      comboProducts: combo,
      bestSelling: bestSelling,
      recentlyViewed: recentlyViewed,
      allProducts: allProducts,
    );
  }

  void selectCategory(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final repository = ref.watch(homeRepositoryProvider);
  return HomeNotifier(repository);
});

final homeTabProvider = StateProvider<int>((ref) => 0);

// Derived provider for filtered products based on category AND search query
final filteredProductsProvider = Provider<List<Product>>((ref) {
  final homeState = ref.watch(homeProvider);
  final allProducts = homeState.allProducts;

  Iterable<Product> products = allProducts;

  // Filter by category
  if (homeState.selectedCategoryId != 'all') {
    products = products.where((p) => p.categoryId == homeState.selectedCategoryId);
  }

  // Filter by search query
  if (homeState.searchQuery.isNotEmpty) {
    final query = homeState.searchQuery.toLowerCase();
    products = products.where((p) => p.name.toLowerCase().contains(query));
  }

  return products.toList();
});
