class ProductModel {
  final int id;
  final String name;
  final int categoryId;
  final int mrp;
  final int price;
  final int discount;
  final double rating;
  final String unit;
  final String image;
  final bool isFeatured;
  final bool isAvailable;

  ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.mrp,
    required this.price,
    required this.discount,
    required this.rating,
    required this.unit,
    required this.image,
    required this.isFeatured,
    required this.isAvailable,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '',
      categoryId: json['categoryId'] as int,
      mrp: (json['mrp'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      discount: (json['discount'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      unit: json['unit']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      isFeatured: json['isFeatured'] as bool? ?? false,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}
