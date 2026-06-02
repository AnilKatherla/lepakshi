class ProductDetailModel {
  final int id;
  final String name;
  final int categoryId;
  final String brand;
  final String description;
  final int mrp;
  final int price;
  final int discount;
  final double averageRating;
  final int totalRatings;
  final bool isAvailable;
  final int stockQty;
  final String unit;
  final List<String> images;
  final List<String> highlights;

  ProductDetailModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.brand,
    required this.description,
    required this.mrp,
    required this.price,
    required this.discount,
    required this.averageRating,
    required this.totalRatings,
    required this.isAvailable,
    required this.stockQty,
    required this.unit,
    required this.images,
    required this.highlights,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    final images = <String>[];
    // collect image1..image5 keys if present
    for (var k in ['image1','image2','image3','image4','image5']) {
      if (json[k] != null) images.add(json[k].toString());
    }

    final highlights = <String>[];
    for (var k in ['highlight1','highlight2','highlight3','highlight4','highlight5']) {
      if (json[k] != null) highlights.add(json[k].toString());
    }

    return ProductDetailModel(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '',
      categoryId: json['categoryId'] as int,
      brand: json['brand']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      mrp: (json['mrp'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      discount: (json['discount'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
      totalRatings: (json['totalRatings'] as num).toInt(),
      isAvailable: json['isAvailable'] as bool? ?? true,
      stockQty: (json['stockQty'] as num).toInt(),
      unit: json['unit']?.toString() ?? '',
      images: images,
      highlights: highlights,
    );
  }
}
