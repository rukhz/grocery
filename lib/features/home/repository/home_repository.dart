import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_app/core/network/api_endpoints.dart';
import 'package:grocery_app/core/network/dio_client.dart';
import 'package:grocery_app/data/services/mock_api_service.dart';
import '../models/category.dart';
import '../models/banner_model.dart';
import '../models/product.dart';
import '../models/product_variant.dart';

class HomeRepository {
  final Dio _dio = DioClient.instance;

  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get(ApiEndpoints.categories);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          final parsedList = list
              .map((json) => Category.fromJson(json as Map<String, dynamic>))
              .toList();
          // Prepend an 'All' category for dashboard filters
          return [
            const Category(id: 0, category: 'All', maincategoryId: 'all'),
            ...parsedList,
          ];
        }
      }
      return MockApiService.categories;
    } catch (e) {
      return MockApiService.categories;
    }
  }

  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _dio.get(ApiEndpoints.banners);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => BannerModel.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
      return MockApiService.banners;
    } catch (e) {
      return MockApiService.banners;
    }
  }

  Future<List<BannerModel>> getOffers() async {
    try {
      final response = await _dio.get(ApiEndpoints.midBanners);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => BannerModel.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
      return MockApiService.mockOffers;
    } catch (e) {
      return MockApiService.mockOffers;
    }
  }

  Future<List<Product>> getComboProducts() async {
    try {
      final response = await _dio.get(ApiEndpoints.comboProducts);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => Product.fromComboJson(json as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback
    }

    // Fallback to offline mock combos
    final allProducts = getAllProductsSync();
    return allProducts.where((p) => p.id == 34 || p.id == 42 || p.id == 44).toList();
  }

  Future<List<Product>> getWholesaleProducts() async {
    try {
      final response = await _dio.get(ApiEndpoints.wholesaleProducts);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => Product.fromWholesaleJson(json as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback
    }

    // Fallback to offline mock wholesale
    final allProducts = getAllProductsSync();
    return allProducts.where((p) => p.id == 37 || p.id == 38 || p.id == 41).toList();
  }

  Future<List<Product>> getBestSelling() async {
    try {
      final response = await _dio.get(ApiEndpoints.bestSelling);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback
    }

    // Fallback to offline mock best selling
    final allProducts = getAllProductsSync();
    return allProducts.where((p) => p.id == 28 || p.id == 33 || p.id == 45).toList();
  }

  Future<List<Product>> getRecentlyViewed() async {
    try {
      final response = await _dio.get(ApiEndpoints.recentlyViewed);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['products'] is List<dynamic>) {
          final List<dynamic> list = data['products'] as List<dynamic>;
          return list
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback
    }

    // Fallback to offline mock recently viewed
    final allProducts = getAllProductsSync();
    return allProducts.where((p) => p.id == 29 || p.id == 34 || p.id == 37).toList();
  }

  Future<List<Product>> getAllProducts() async {
    try {
      final response = await _dio.get(ApiEndpoints.products);
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
      return MockApiService.allProducts;
    } catch (e) {
      return MockApiService.allProducts;
    }
  }

  List<Product> getAllProductsSync() {
    return MockApiService.allProducts;
  }

  Future<List<ProductVariant>> getProductVariants(String parentProductId) async {
    try {
      final response = await _dio.get('${ApiEndpoints.productVariants}?product_id=$parentProductId');
      if (response.statusCode == 200) {
        final dynamic data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final List<dynamic> list = data['data'] as List<dynamic>;
          return list
              .map((json) => ProductVariant.fromJson(json as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback to mocks
    }

    // Fallback mock variants for Apple and Grapes parent product codes
    if (parentProductId == 'PRDT0002') {
      return const [
        ProductVariant(
          variantId: 101,
          productId: 'PRDT0002',
          variantName: '500g',
          sellingPrice: '55.00',
          sellingBasePrice: '60.00',
          sellingDiscount: '10',
          sellingDiscountType: 'fixed',
          availableStock: 20,
        ),
        ProductVariant(
          variantId: 102,
          productId: 'PRDT0002',
          variantName: '1 Kg',
          sellingPrice: '100.00',
          sellingBasePrice: '110.00',
          sellingDiscount: '10',
          sellingDiscountType: 'fixed',
          availableStock: 18,
        ),
      ];
    } else if (parentProductId == 'PRDT0007') {
      return const [
        ProductVariant(
          variantId: 201,
          productId: 'PRDT0007',
          variantName: 'Pack of 1',
          sellingPrice: '44.00',
          sellingBasePrice: '50.00',
          sellingDiscount: '10',
          sellingDiscountType: 'fixed',
          availableStock: 15,
        ),
        ProductVariant(
          variantId: 202,
          productId: 'PRDT0007',
          variantName: 'Pack of 2',
          sellingPrice: '80.00',
          sellingBasePrice: '95.00',
          sellingDiscount: '15',
          sellingDiscountType: 'fixed',
          availableStock: 23,
        ),
      ];
    } else if (parentProductId == 'PRDT0011') {
      return const [
        ProductVariant(
          variantId: 301,
          productId: 'PRDT0011',
          variantName: 'Full Sleeve',
          sellingPrice: '1499.40',
          sellingBasePrice: '1500.00',
          sellingDiscount: '2',
          sellingDiscountType: 'percentage',
          availableStock: 80,
        ),
        ProductVariant(
          variantId: 302,
          productId: 'PRDT0011',
          variantName: 'Short Sleeve',
          sellingPrice: '1399.40',
          sellingBasePrice: '1400.00',
          sellingDiscount: '2',
          sellingDiscountType: 'percentage',
          availableStock: 84,
        ),
      ];
    }

    return const [];
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});
