import 'food_model.dart';

class CartModel {
  final FoodModel foodItem;
  int quantity;
  String selectedSize;
  List<String> selectedOptions;

  CartModel({
    required this.foodItem,
    this.quantity = 1,
    this.selectedSize = 'Medium',
    List<String>? selectedOptions,
  }) : selectedOptions = selectedOptions ?? [];

  double get totalPrice => foodItem.activePrice * quantity;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      foodItem: FoodModel.fromJson(json['foodItem'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      selectedSize: json['selectedSize'] as String? ?? 'Medium',
      selectedOptions: (json['selectedOptions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'selectedSize': selectedSize,
      'selectedOptions': selectedOptions,
    };
  }
}
