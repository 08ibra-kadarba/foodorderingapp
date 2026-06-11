import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = 'Cash on Delivery';
  late String _deliveryAddress;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _deliveryAddress = auth.userProfile['address'] ?? '123 Main St, Mogadishu';
  }

  void _showChangeAddressDialog() {
    final controller = TextEditingController(text: _deliveryAddress);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Delivery Address'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Enter new address'),
            maxLines: 2,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.secondaryText)),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _deliveryAddress = controller.text.trim();
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Update', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        );
      },
    );
  }

  void _handlePlaceOrder() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final orderProv = Provider.of<OrderProvider>(context, listen: false);

    if (cart.cartItems.isEmpty) return;

    final success = await orderProv.placeOrder(
      items: cart.cartItems,
      totalAmount: cart.total,
      address: _deliveryAddress,
      paymentMethod: _selectedPaymentMethod,
    );

    if (mounted) {
      if (success) {
        // Clear cart items
        cart.clearCart();
        // Show thank you dialog
        _showThankYouDialog();
      } else {
        Helpers.showSnackBar(context, 'Failed to place order. Try again.', isError: true);
      }
    }
  }

  void _showThankYouDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/img/thank_you.png',
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                    size: 100,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Thank You!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your order has been placed successfully. We are preparing it for delivery.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Track My Orders',
                  onPressed: () {
                    // Pop dialog, pop checkout screen, pop cart screen, and route to OrdersScreen
                    Navigator.pop(context); // pop dialog
                    Navigator.pushReplacementNamed(context, AppRoutes.orders);
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    // Pop dialog, navigate back to Home dashboard
                    Navigator.pop(context); // pop dialog
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                  },
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final orderProv = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryText),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery Address Block
              const Text(
                'Delivery Address',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/img/location-pin.png',
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.location_on_outlined),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        _deliveryAddress,
                        style: const TextStyle(fontSize: 14, color: AppColors.primaryText),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _showChangeAddressDialog,
                      child: const Text('Change', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Payment Method Block
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
              ),
              const SizedBox(height: 12),
              _buildPaymentOption('Cash on Delivery', 'assets/img/cash.png', Icons.money),
              const SizedBox(height: 12),
              _buildPaymentOption('Credit/Debit Card', 'assets/img/visa_icon.png', Icons.credit_card),
              const SizedBox(height: 12),
              _buildPaymentOption('PayPal', 'assets/img/paypal.png', Icons.payment),
              const SizedBox(height: 28),
              // Order billing calculations block
              const Text(
                'Payment Summary',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryText),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow('Sub Total', Helpers.formatPrice(cart.subtotal)),
                    const SizedBox(height: 10),
                    _buildSummaryRow('Delivery Cost', Helpers.formatPrice(cart.deliveryFee)),
                    const SizedBox(height: 10),
                    _buildSummaryRow('Tax (8%)', Helpers.formatPrice(cart.tax)),
                    const Divider(height: 24, color: AppColors.border),
                    _buildSummaryRow('Total Amount', Helpers.formatPrice(cart.total), isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              CustomButton(
                text: 'Send Order',
                isLoading: orderProv.isLoading,
                onPressed: _handlePlaceOrder,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String method, String assetPath, IconData fallback) {
    final isSelected = _selectedPaymentMethod == method;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: method,
              groupValue: _selectedPaymentMethod,
              activeColor: AppColors.primary,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedPaymentMethod = val;
                  });
                }
              },
            ),
            const SizedBox(width: 8),
            Text(
              method,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryText),
            ),
            const Spacer(),
            Image.asset(
              assetPath,
              height: 24,
              errorBuilder: (context, error, stackTrace) => Icon(fallback, color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.primaryText : AppColors.secondaryText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isBold ? AppColors.primary : AppColors.primaryText,
          ),
        ),
      ],
    );
  }
}
