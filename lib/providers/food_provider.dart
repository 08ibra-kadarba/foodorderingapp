import 'package:flutter/material.dart';
import '../core/services/api_service.dart';
import '../models/category_model.dart';
import '../models/food_model.dart';

class FoodProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CategoryModel> _categories = [];
  List<FoodModel> _foods = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<CategoryModel> get categories => _categories;
  List<FoodModel> get foods => _foods;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> loadFoodData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _apiService.fetchCategories();
      _foods = await _apiService.fetchFoods();
    } catch (e) {
      // Handle error silently or log
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<FoodModel> get filteredFoods {
    return _foods.where((food) {
      final matchesCategory = _selectedCategory == 'All' || food.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchesSearch = food.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          food.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<FoodModel> get popularFoods {
    return _foods.where((food) => food.isPopular).toList();
  }

  List<FoodModel> get offerFoods {
    return _foods.where((food) => food.isOffer).toList();
  }
}
