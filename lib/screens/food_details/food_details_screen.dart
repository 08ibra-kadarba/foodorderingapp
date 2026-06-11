import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../models/food_model.dart';
import '../../providers/cart_provider.dart';
import '../../utils/helpers.dart';

class FoodDetailsScreen extends StatefulWidget {
  final FoodModel foodItem;

  const FoodDetailsScreen({super.key, required this.foodItem});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int _quantity = 1;
  String _selectedSize = 'Medium';
  final List<String> _selectedAddons = [];

  final List<Map<String, dynamic>> _sizes = [
    {'label': 'Small', 'price': -1.5},
    {'label': 'Medium', 'price': 0.0},
    {'label': 'Large', 'price': 2.0},
  ];

  final List<String> _addons = [
    'Extra Cheese',
    'Extra Sauce',
    'Add Mushrooms',
  ];

  double get _calculatedUnitPrice {
    double sizePriceAdj = 0.0;
    final sizeObj = _sizes.firstWhere((s) => s['label'] == _selectedSize, orElse: () => _sizes[1]);
    sizePriceAdj = sizeObj['price'] as double;
    
    // Addons price (fixed $1 per addon)
    double addonsPrice = _selectedAddons.length * 1.0;

    return widget.foodItem.activePrice + sizePriceAdj + addonsPrice;
  }

  double get _totalPrice => _calculatedUnitPrice * _quantity;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      body: Stack(
        children: [
          // Scrolling Details Layout
          Positioned.fill(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food Header Image Backdrop
                  Stack(
                    children: [
                      Container(
                        height: 320,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(widget.foodItem.image),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      // Top gradient for back button visibility
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 90,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          widget.foodItem.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Ratings Row
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.ratingStar, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              widget.foodItem.rating.toString(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${widget.foodItem.reviewsCount} ratings)',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.placeholderText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Price tag
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Price',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  Helpers.formatPrice(widget.foodItem.activePrice),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            // Quantity controls
                            Row(
                              children: [
                                _buildQuantityBtn(
                                  icon: Icons.remove,
                                  onTap: () {
                                    if (_quantity > 1) {
                                      setState(() {
                                        _quantity--;
                                      });
                                    }
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    '$_quantity',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                _buildQuantityBtn(
                                  icon: Icons.add,
                                  onTap: () {
                                    setState(() {
                                      _quantity++;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.foodItem.description,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Size customization
                        const Text(
                          'Select Portion Size',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: _sizes.map((sz) {
                            final isSelected = _selectedSize == sz['label'];
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSize = sz['label'] as String;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : const Color(0xFFF2F2F2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${sz['label']}',
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : AppColors.primaryText,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                        // Addons customization
                        const Text(
                          'Add-Ons (Optional)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._addons.map((addon) {
                          final isSelected = _selectedAddons.contains(addon);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(addon, style: const TextStyle(fontSize: 14)),
                            value: isSelected,
                            activeColor: AppColors.primary,
                            onChanged: (bool? val) {
                              setState(() {
                                if (val == true) {
                                  _selectedAddons.add(addon);
                                } else {
                                  _selectedAddons.remove(addon);
                                }
                              });
                            },
                          );
                        }),
                        const SizedBox(height: 100), // spacing for bottom bar
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Top Sticky Back Button
          Positioned(
            top: 40,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              radius: 20,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryText, size: 16),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          // Bottom Sticky Add To Cart Panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Total Price',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Helpers.formatPrice(_totalPrice),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: CustomButton(
                      text: 'Add to Cart',
                      onPressed: () {
                        // We need a modified FoodModel with the adjusted price based on size adjustments if necessary,
                        // but CartModel already holds size and calculations. Let's pass the base item
                        cartProvider.addToCart(
                          widget.foodItem,
                          quantity: _quantity,
                          size: _selectedSize,
                          options: _selectedAddons,
                        );
                        Helpers.showSnackBar(context, 'Added ${widget.foodItem.name} to cart!');
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}
