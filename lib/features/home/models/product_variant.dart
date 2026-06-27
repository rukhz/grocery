class ProductVariant {
  final int variantId;
  final String productId;
  final String variantName;
  final String sellingPrice;
  final String sellingBasePrice;
  final String? sellingDiscount;
  final String? sellingDiscountType;
  final int availableStock;

  const ProductVariant({
    required this.variantId,
    required this.productId,
    required this.variantName,
    required this.sellingPrice,
    required this.sellingBasePrice,
    this.sellingDiscount,
    this.sellingDiscountType,
    required this.availableStock,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      variantId: json['variant_id'] as int? ?? json['id'] as int? ?? 0,
      productId: json['product_id'] as String? ?? '',
      variantName: json['variant_name'] as String? ?? '',
      sellingPrice: json['selling_price'] as String? ?? '0.00',
      sellingBasePrice: json['selling_base_price'] as String? ?? '0.00',
      sellingDiscount: json['selling_discount'] as String?,
      sellingDiscountType: json['selling_discount_type'] as String?,
      availableStock: json['available_stock'] as int? ?? 0,
    );
  }
}
