class FoodModel {
  final String id;
  final String name;
  final String image;
  final String description;
  final double price;
  final double rating;
  final int reviewsCount;
  final String category;
  final bool isPopular;
  final bool isOffer;
  final double? discountPrice;

  FoodModel({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.price,
    this.rating = 4.5,
    this.reviewsCount = 100,
    required this.category,
    this.isPopular = false,
    this.isOffer = false,
    this.discountPrice,
  });

  double get activePrice => (isOffer && discountPrice != null) ? discountPrice! : price;

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] as String,
      name: json['name'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num? ?? 4.5).toDouble(),
      reviewsCount: json['reviewsCount'] as int? ?? 100,
      category: json['category'] as String,
      isPopular: json['isPopular'] as bool? ?? false,
      isOffer: json['isOffer'] as bool? ?? false,
      discountPrice: json['discountPrice'] != null ? (json['discountPrice'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'description': description,
      'price': price,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'category': category,
      'isPopular': isPopular,
      'isOffer': isOffer,
      'discountPrice': discountPrice,
    };
  }
}
