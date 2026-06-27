import 'package:grocery_app/core/network/api_constants.dart';

class BannerModel {
  final int id;
  
  final String image;
  final int isActive;


  const BannerModel({
    required this.id,
    
    required this.image,
    required this.isActive,
   
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int? ?? 0,
     
      image: json['image'] as String? ?? '',
      isActive: json['is_active'] as int? ?? 0,
      
    );
  }

  String get imageUrl {
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    return '${ApiConstants.imageBaseUrl}$image';
  }
}
