import 'package:flutter/material.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/food_details/food_details_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash/splash_screen.dart';
// 1. Import your onboarding or alternative landing screen here
// import '../screens/onboarding/onboarding_screen.dart';
import '../models/food_model.dart';

class AppRoutes {
  static const String splash = '/splash';

  static const String login = '/login';
  static const String signUp = '/signup';
  static const String home = '/home';
  static const String foodDetails = '/food-details';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String profile = '/profile';
  // 2. Added the onboarding route string used in your SignInScreen
  static const String onboarding = '/onboarding';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const SignInScreen());
      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case foodDetails:
        final foodItem = settings.arguments as FoodModel;
        return MaterialPageRoute(
          builder: (_) => FoodDetailsScreen(foodItem: foodItem),
        );
      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case checkout:
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());
      case orders:
        return MaterialPageRoute(builder: (_) => const OrdersScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

    // 3. Handle the onboarding route generation
      case onboarding:
      // Replace PlaceholderScreen with your actual screen class once created
        return MaterialPageRoute(builder: (_) => const PlaceholderOnboardingScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}

// Temporary placeholder widget until you hook up your actual First Login UI
class PlaceholderOnboardingScreen extends StatelessWidget {
  const PlaceholderOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Verification')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mark_email_unread_rounded, size: 80, color: Colors.orange),
              const SizedBox(height: 24),
              const Text(
                'First Time Login Detected',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Please check your email inbox to activate your account before logging in for the first time.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                child: const Text('Back to Sign In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}