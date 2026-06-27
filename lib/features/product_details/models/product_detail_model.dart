import 'package:grocery_app/core/network/api_constants.dart';
import '../../home/models/product.dart';

class ProductDetailModel {
  final int id;
  final String productId;
  final String name;
  final String price;
  final String? description;
  final String? image;
  final int stockQuantity;
  final bool isFavorite;
  final double productDiscountPercentage;
  final String? brandName;
  final String? brandImage;

  const ProductDetailModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    this.description,
    this.image,
    required this.stockQuantity,
    required this.isFavorite,
    required this.productDiscountPercentage,
    this.brandName,
    this.brandImage,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailModel(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: json['price'] as String? ?? '0.00',
      description: json['description'] as String?,
      image: json['image'] as String?,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      isFavorite: json['is_favorite'] as bool? ?? false,
      productDiscountPercentage: json['product_discount_percentage'] != null
          ? double.tryParse(json['product_discount_percentage'].toString()) ?? 0.0
          : 0.0,
      brandName: json['brand_name'] as String?,
      brandImage: json['brand_image'] as String?,
    );
  }

  String get imageUrl {
    if (image == null || image!.isEmpty) {
      return '';
    }
    if (image!.startsWith('http://') || image!.startsWith('https://')) {
      return image!;
    }
    return '${ApiConstants.imageBaseUrl}$image';
  }

  Product get toProduct {
    return Product(
      id: id,
      productId: productId,
      product: name,
      image: image,
      sellingPrice: price,
      sellingBasePrice: price,
      sellingDiscount: null,
      sellingDiscountType: null,
      productDiscountPercentage: productDiscountPercentage,
      type: 'Individual',
      variantCount: 0,
      productSubName: null,
      availableStock: stockQuantity,
      status: 1,
      categoryId: '',
    );
  }
}
