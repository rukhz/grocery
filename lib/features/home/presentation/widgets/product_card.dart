import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../models/product.dart';
import '../../models/product_variant.dart';
import '../../repository/home_repository.dart';
import '../../../../core/widgets/custom_image.dart';
import '../../../cart/providers/cart_provider.dart';
import '../../../product_details/presentation/screens/product_detail_screen.dart';

class ProductCard extends ConsumerWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  void _showVariantBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _VariantSheetContent(parentProduct: product);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final isVariantProduct = product.type == 'Main';

    int quantity = 0;
    if (isVariantProduct) {
      cart.forEach((key, qty) {
        final idVal = int.tryParse(key);
        if (idVal != null) {
          if (product.productId == 'PRDT0002' && (idVal == 101 || idVal == 102)) {
            quantity += qty;
          } else if (product.productId == 'PRDT0007' && (idVal == 201 || idVal == 202)) {
            quantity += qty;
          } else if (product.productId == 'PRDT0011' && (idVal == 301 || idVal == 302)) {
            quantity += qty;
          }
        }
      });
    } else {
      quantity = cart[product.id.toString()] ?? 0;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppSpacing.borderMedium,
          border: Border.all(color: AppColors.border, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.015),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Container
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s),
                      child: CustomImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.contain,
                        borderRadius: AppSpacing.radiusSmall,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // Product Name
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        fontSize: 13,
                      ),
                ),

                // Unit size
                if (product.unit.isNotEmpty)
                  Text(
                    product.unit,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textGrey,
                          fontSize: 10,
                        ),
                  ),
                const SizedBox(height: AppSpacing.s),

                // Price and Add Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '₹${product.price.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                                fontSize: 14,
                              ),
                        ),
                      ],
                    ),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                      child: isVariantProduct
                          ? Column(
                              key: const ValueKey('variant_options_badge'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () => _showVariantBottomSheet(context, ref),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.s),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      borderRadius: AppSpacing.borderSmall,
                                    ),
                                    child: const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: AppColors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border, width: 0.8),
                                  ),
                                  child: Text(
                                    '${product.variantCount} options',
                                    style: const TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : quantity == 0
                              ? GestureDetector(
                                  key: const ValueKey('add_btn'),
                                  onTap: () {
                                    ref.read(cartProvider.notifier).addToCart(product);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${product.name} added to cart!'),
                                        duration: const Duration(seconds: 1),
                                        behavior: SnackBarBehavior.floating,
                                        width: 200,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.s),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      borderRadius: AppSpacing.borderSmall,
                                    ),
                                    child: const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: AppColors.white,
                                      size: 16,
                                    ),
                                  ),
                                )
                              : Container(
                                  key: const ValueKey('qty_control'),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreen,
                                    borderRadius: AppSpacing.borderSmall,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () => ref.read(cartProvider.notifier).removeFromCart(product),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(Icons.remove, size: 12, color: AppColors.white),
                                        ),
                                      ),
                                      Text(
                                        '$quantity',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => ref.read(cartProvider.notifier).addToCart(product),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(Icons.add, size: 12, color: AppColors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Discount Badge
          if (product.discountBadgeText != null)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: const BoxDecoration(
                  color: AppColors.accentYellow,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
                child: Text(
                  product.discountBadgeText!,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
}

class _VariantSheetContent extends ConsumerStatefulWidget {
  final Product parentProduct;

  const _VariantSheetContent({required this.parentProduct});

  @override
  ConsumerState<_VariantSheetContent> createState() => _VariantSheetContentState();
}

class _VariantSheetContentState extends ConsumerState<_VariantSheetContent> {
  List<ProductVariant>? _variants;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchVariants();
  }

  Future<void> _fetchVariants() async {
    try {
      final repository = ref.read(homeRepositoryProvider);
      final variants = await repository.getProductVariants(widget.parentProduct.productId);
      if (mounted) {
        setState(() {
          _variants = variants;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load options';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.parentProduct.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textDark,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Text(
            'Select Option',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0),
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (_variants == null || _variants!.isEmpty)
            const Center(
              child: Text('No options available for this product'),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _variants!.length,
                itemBuilder: (context, index) {
                  final variant = _variants![index];
                  final variantKey = variant.variantId.toString();
                  final variantQty = cart[variantKey] ?? 0;

                  // Create the pseudo-product to pass to cart
                  final variantProduct = Product(
                    id: variant.variantId,
                    productId: widget.parentProduct.productId,
                    product: '${widget.parentProduct.product} (${variant.variantName})',
                    image: widget.parentProduct.image,
                    sellingPrice: variant.sellingPrice,
                    sellingBasePrice: variant.sellingBasePrice,
                    sellingDiscount: variant.sellingDiscount,
                    sellingDiscountType: variant.sellingDiscountType,
                    productDiscountPercentage: 0.0,
                    type: 'Individual',
                    variantCount: 0,
                    productSubName: variant.variantName,
                    availableStock: variant.availableStock,
                    status: 1,
                    categoryId: widget.parentProduct.categoryId,
                  );

                  final double sellingPrice = double.tryParse(variant.sellingPrice) ?? 0.0;
                  final double basePrice = double.tryParse(variant.sellingBasePrice) ?? 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.m),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                variant.variantName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    '₹${sellingPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: AppColors.primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (basePrice > sellingPrice) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '₹${basePrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: AppColors.textGrey,
                                        fontSize: 11,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (variantQty == 0)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppSpacing.borderSmall,
                              ),
                            ),
                            onPressed: () {
                              ref.read(cartProvider.notifier).addToCart(variantProduct);
                            },
                            child: const Text('Add', style: TextStyle(fontSize: 12)),
                          )
                        else
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: AppColors.primaryGreen),
                                onPressed: () {
                                  ref.read(cartProvider.notifier).removeFromCart(variantProduct);
                                },
                              ),
                              Text(
                                '$variantQty',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: AppColors.primaryGreen),
                                onPressed: () {
                                  ref.read(cartProvider.notifier).addToCart(variantProduct);
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
