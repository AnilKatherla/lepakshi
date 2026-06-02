class BannerModel {
  final int id;
  final String image;
  final String title;

  BannerModel({required this.id, required this.image, required this.title});

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int,
      image: json['image']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
    );
  }
}
