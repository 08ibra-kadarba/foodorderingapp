import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/food_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartModel> _cartItems = [];

  List<CartModel> get cartItems => _cartItems;

  int get totalItemsCount {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get deliveryFee => _cartItems.isEmpty ? 0.0 : 2.99;

  double get tax => subtotal * 0.08; // 8% tax

  double get total => subtotal + deliveryFee + tax;

  void addToCart(FoodModel foodItem, {int quantity = 1, String size = 'Medium', List<String>? options}) {
    // Check if item already exists in cart with same size and options
    final existingIndex = _cartItems.indexWhere((item) =>
        item.foodItem.id == foodItem.id &&
        item.selectedSize == size &&
        _listEquals(item.selectedOptions, options ?? []));

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += quantity;
    } else {
      _cartItems.add(CartModel(
        foodItem: foodItem,
        quantity: quantity,
        selectedSize: size,
        selectedOptions: options ?? [],
      ));
    }
    notifyListeners();
  }

  void removeFromCart(String foodId, String size) {
    _cartItems.removeWhere((item) => item.foodItem.id == foodId && item.selectedSize == size);
    notifyListeners();
  }

  void updateQuantity(String foodId, String size, int quantity) {
    final index = _cartItems.indexWhere((item) => item.foodItem.id == foodId && item.selectedSize == size);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  bool _listEquals(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }
}
