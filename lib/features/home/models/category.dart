class Category {
  final int id;
  final String category;
  final String maincategoryId;

  const Category({
    required this.id,
    required this.category,
    required this.maincategoryId,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int? ?? 0,
      category: json['category'] as String? ?? '',
      maincategoryId: json['maincategory_id'] as String? ?? '',
    );
  }
}
