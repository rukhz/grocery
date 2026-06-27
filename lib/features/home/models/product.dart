import 'package:grocery_app/core/network/api_constants.dart';

class Product {
  final int id;
  final String productId;
  final String product;
  final String? image;
  final String sellingPrice;
  final String sellingBasePrice;
  final String? sellingDiscount;
  final String? sellingDiscountType;
  final double productDiscountPercentage;
  final String type;
  final int variantCount;
  final String? productSubName;
  final int availableStock;
  final int status;
  final String categoryId;

  const Product({
    required this.id,
    required this.productId,
    required this.product,
    this.image,
    required this.sellingPrice,
    required this.sellingBasePrice,
    this.sellingDiscount,
    this.sellingDiscountType,
    required this.productDiscountPercentage,
    required this.type,
    required this.variantCount,
    this.productSubName,
    required this.availableStock,
    required this.status,
    required this.categoryId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as String? ?? '',
      product: json['product'] as String? ?? '',
      image: json['image'] as String?,
      sellingPrice: json['selling_price'] as String? ?? '0.00',
      sellingBasePrice: json['selling_base_price'] as String? ?? '0.00',
      sellingDiscount: json['selling_discount'] as String?,
      sellingDiscountType: json['selling_discount_type'] as String?,
      productDiscountPercentage: json['product_discount_percentage'] != null
          ? double.tryParse(json['product_discount_percentage'].toString()) ?? 0.0
          : 0.0,
      type: json['type'] as String? ?? 'Individual',
      variantCount: json['variant_count'] as int? ?? 0,
      productSubName: json['product_sub_name'] as String?,
      availableStock: json['available_stock'] as int? ?? 0,
      status: json['status'] as int? ?? 0,
      categoryId: json['category_id'] as String? ?? '',
    );
  }

  factory Product.fromComboJson(Map<String, dynamic> json) {
    final basePriceVal = double.tryParse(json['base_price']?.toString() ?? '0.00') ?? 0.0;
    final discountedPriceVal = double.tryParse(json['discounted_price']?.toString() ?? '0.00') ?? 0.0;

    double pct = 0.0;
    if (json['discount_type'] == 'percentage') {
      pct = double.tryParse(json['discount']?.toString() ?? '') ?? 0.0;
    } else if (basePriceVal > 0) {
      pct = ((basePriceVal - discountedPriceVal) / basePriceVal) * 100;
    }

    return Product(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as String? ?? '',
      product: json['product'] as String? ?? '',
      image: json['image'] as String?,
      sellingPrice: json['price'] as String? ?? '0.00',
      sellingBasePrice: json['base_price'] as String? ?? json['price'] as String? ?? '0.00',
      sellingDiscount: json['discount']?.toString(),
      sellingDiscountType: json['discount_type'] as String?,
      productDiscountPercentage: pct,
      type: 'Individual',
      variantCount: json['variant_count'] as int? ?? 0,
      productSubName: json['display_variant'] as String?,
      availableStock: int.tryParse(json['quantity']?.toString() ?? '') ?? 0,
      status: 1,
      categoryId: '',
    );
  }

  factory Product.fromWholesaleJson(Map<String, dynamic> json) {
    final basePriceVal = double.tryParse(json['base_price']?.toString() ?? '0.00') ?? 0.0;
    final discountedPriceVal = double.tryParse(json['discounted_price']?.toString() ?? '0.00') ?? 0.0;

    double pct = 0.0;
    if (json['discount_type'] == 'percentage') {
      pct = double.tryParse(json['discount']?.toString() ?? '') ?? 0.0;
    } else if (basePriceVal > 0) {
      pct = ((basePriceVal - discountedPriceVal) / basePriceVal) * 100;
    }

    return Product(
      id: json['id'] as int? ?? 0,
      productId: json['product_id'] as String? ?? '',
      product: json['product'] as String? ?? '',
      image: json['image'] as String?,
      sellingPrice: json['price'] as String? ?? '0.00',
      sellingBasePrice: json['base_price'] as String? ?? json['price'] as String? ?? '0.00',
      sellingDiscount: json['discount']?.toString(),
      sellingDiscountType: json['discount_type'] as String?,
      productDiscountPercentage: pct,
      type: json['type'] as String? ?? 'Individual',
      variantCount: json['variant_count'] as int? ?? 0,
      productSubName: json['display_variant'] as String? ?? json['single_product_attribute'] as String?,
      availableStock: int.tryParse(json['quantity']?.toString() ?? '') ?? 0,
      status: 1,
      categoryId: '',
    );
  }

  // Backward-compatible getters
  String get name => product;
  double get price => double.tryParse(sellingPrice) ?? 0.0;
  double get basePrice => double.tryParse(sellingBasePrice) ?? 0.0;
  String get unit => productSubName ?? '';
  double get discountPercentage => productDiscountPercentage;

  String? get discountBadgeText {
    if (sellingDiscountType == 'fixed') {
      if (sellingDiscount != null && sellingDiscount != '0') {
        final val = double.tryParse(sellingDiscount!);
        if (val != null && val > 0) {
          return '₹${val.toStringAsFixed(0)} OFF';
        }
      }
    } else if (sellingDiscountType == 'percentage') {
      final val = productDiscountPercentage;
      if (val > 0) {
        return '${val.toStringAsFixed(0)}% OFF';
      }
    }
    return null;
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

  double get discountedPrice {
    return price;
  }
}
