import '../../features/home/models/category.dart';
import '../../features/home/models/product.dart';
import '../../features/home/models/offer.dart';
import '../../features/home/models/banner_model.dart';

class MockApiService {
  static final List<Category> categories = [
    const Category(id: 0, category: 'All', maincategoryId: 'all'),
    const Category(id: 7, category: 'Fruits & Vegetables', maincategoryId: 'fruits'),
    const Category(id: 7, category: 'Vegetables', maincategoryId: 'vegetables'),
    const Category(id: 1, category: 'Meat', maincategoryId: 'meat'),
  ];

  static final List<Product> allProducts = [
    const Product(
      id: 28,
      productId: 'PRDT0001',
      product: 'Orange',
      image: 'product_image/1779862352.jpg',
      sellingPrice: '44.00',
      sellingBasePrice: '50.00',
      sellingDiscount: '10',
      sellingDiscountType: 'fixed',
      productDiscountPercentage: 20.0,
      type: 'Individual',
      variantCount: 0,
      productSubName: '1 Kg',
      availableStock: 30,
      status: 1,
      categoryId: 'fruits',
    ),
    const Product(
      id: 29,
      productId: 'PRDT0002',
      product: 'Apple',
      image: null,
      sellingPrice: '55.00',
      sellingBasePrice: '60.00',
      sellingDiscount: '10',
      sellingDiscountType: 'fixed',
      productDiscountPercentage: 16.67,
      type: 'Main',
      variantCount: 2,
      productSubName: '500g, 1 Kg',
      availableStock: 38,
      status: 1,
      categoryId: 'fruits',
    ),
    const Product(
      id: 33,
      productId: 'PRDT0006',
      product: 'Onion',
      image: 'product_image/1779863398.jpg',
      sellingPrice: '33.60',
      sellingBasePrice: '40.00',
      sellingDiscount: '10',
      sellingDiscountType: 'fixed',
      productDiscountPercentage: 25.0,
      type: 'Individual',
      variantCount: 0,
      productSubName: '1 Kg',
      availableStock: 21,
      status: 1,
      categoryId: 'vegetables',
    ),
    const Product(
      id: 34,
      productId: 'PRDT0007',
      product: 'Grapes',
      image: null,
      sellingPrice: '44.00',
      sellingBasePrice: '50.00',
      sellingDiscount: '10',
      sellingDiscountType: 'fixed',
      productDiscountPercentage: 20.0,
      type: 'Main',
      variantCount: 2,
      productSubName: 'Pack of 1, Pack of 2',
      availableStock: 38,
      status: 1,
      categoryId: 'fruits',
    ),
    const Product(
      id: 37,
      productId: 'PRDT0010',
      product: 'PrdABTest',
      image: 'product_image/1781100549.jpeg',
      sellingPrice: '1286.74',
      sellingBasePrice: '1300.00',
      sellingDiscount: '2',
      sellingDiscountType: 'percentage',
      productDiscountPercentage: 2.0,
      type: 'Individual',
      variantCount: 0,
      productSubName: 'X',
      availableStock: 98,
      status: 1,
      categoryId: 'meat',
    ),
    const Product(
      id: 38,
      productId: 'PRDT0011',
      product: 'PrdACTest',
      image: null,
      sellingPrice: '1499.40',
      sellingBasePrice: '1500.00',
      sellingDiscount: '2',
      sellingDiscountType: 'percentage',
      productDiscountPercentage: 2.0,
      type: 'Main',
      variantCount: 2,
      productSubName: 'Full Sleeve, Short Sleeve',
      availableStock: 164,
      status: 1,
      categoryId: 'meat',
    ),
  ];

  static final List<BannerModel> banners = [
    const BannerModel(
      id: 1,
      image: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=600&q=80',
      isActive: 1,
    ),
    const BannerModel(
      id: 2,
      image: 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=600&q=80',
      isActive: 1,
    ),
  ];

  static final List<Offer> offers = [
    const Offer(
      id: 'offer_pulses',
      title: 'Pulses',
      imageUrl: 'https://images.unsplash.com/photo-1585998080582-54776bc7e98c?w=400&q=80',
      backgroundColorCode: '0xFFF5B47A',
    ),
    const Offer(
      id: 'offer_rice',
      title: 'Rice',
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&q=80',
      backgroundColorCode: '0xFF81C784',
    ),
  ];

  static final List<BannerModel> mockOffers = [
    const BannerModel(
      id: 1,
      image: 'midbanner_image/1778150454.jpg',
      isActive: 1,
    ),
  ];
}
