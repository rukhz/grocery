import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_app/core/network/api_endpoints.dart';
import 'package:grocery_app/core/network/dio_client.dart';
import '../models/product_detail_model.dart';

class ProductDetailsRepository {
  final Dio _dio = DioClient.instance;

  Future<ProductDetailModel> getProductDetails(int id) async {
    final response = await _dio.get('${ApiEndpoints.productDetails}?id=$id');
    if (response.statusCode == 200) {
      final dynamic data = response.data;
      if (data is Map<String, dynamic> && data['success'] == true) {
        return ProductDetailModel.fromJson(data['data'] as Map<String, dynamic>);
      }
    }
    throw Exception('Failed to load product details');
  }
}

final productDetailsRepositoryProvider = Provider<ProductDetailsRepository>((ref) {
  return ProductDetailsRepository();
});
