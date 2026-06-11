import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  static const String _keyOrders = 'placed_orders';

  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? ordersJson = prefs.getString(_keyOrders);
      if (ordersJson != null) {
        final List<dynamic> decoded = json.decode(ordersJson);
        _orders = decoded.map((item) => OrderModel.fromJson(item as Map<String, dynamic>)).toList();
        // Sort orders by newest first
        _orders.sort((a, b) => b.date.compareTo(a.date));
      }
    } catch (e) {
      // Handle error silently
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> placeOrder({
    required List<CartModel> items,
    required double totalAmount,
    required String address,
    required String paymentMethod,
  }) async {
    if (items.isEmpty) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final newOrder = OrderModel(
        id: orderId,
        items: List.from(items),
        totalAmount: totalAmount,
        date: DateTime.now(),
        status: 'Pending',
        deliveryAddress: address,
        paymentMethod: paymentMethod,
      );

      _orders.insert(0, newOrder);

      // Persist to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final ordersMap = _orders.map((o) => o.toJson()).toList();
      await prefs.setString(_keyOrders, json.encode(ordersMap));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
