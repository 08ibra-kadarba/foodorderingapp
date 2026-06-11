class CategoryModel {
  final String id;
  final String name;
  final String image;
  final int itemCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    this.itemCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      image: json['image'] as String,
      itemCount: json['itemCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'itemCount': itemCount,
    };
  }
}
