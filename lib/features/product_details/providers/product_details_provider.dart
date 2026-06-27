import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_detail_model.dart';
import '../repository/product_details_repository.dart';

final productDetailsProvider = FutureProvider.family<ProductDetailModel, int>((ref, id) async {
  final repository = ref.watch(productDetailsRepositoryProvider);
  return repository.getProductDetails(id);
});
