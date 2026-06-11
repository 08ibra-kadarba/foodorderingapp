import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        if (success) {
          // 1. Check if this is the user's first time logging in.
          // Note: Ensure your AuthProvider has an 'isFirstLogin' boolean or similar flag getter.
          if (authProvider.isFirstLogin) {
            Helpers.showSnackBar(
              context,
              'First-time login detected. Please complete your profile setup.',
              isError: false,
            );
            // Redirect them to an onboarding screen instead of the home page
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.onboarding, (route) => false);
          } else {
            Helpers.showSnackBar(context, 'Account created successfully! Please login.');

            // Waxaan u diraynaa shaashadda Login-ka
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
          }
        } else {
          Helpers.showSnackBar(
            context,
            'Login failed. Please enter a valid email and a password of at least 6 characters.',
            isError: true,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    AppStrings.loginTitle,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    AppStrings.loginSub,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 36),
                  CustomTextField(
                    controller: _emailController,
                    hintText: AppStrings.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                    focusNode: _emailFocus,
                    nextFocusNode: _passwordFocus,
                  ),
                  const SizedBox(height: 28),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: AppStrings.password,
                    isPassword: true,
                    validator: Validators.validatePassword,
                    focusNode: _passwordFocus,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 28),
                  CustomButton(
                    text: 'Login',
                    isLoading: authProvider.isLoading,
                    onPressed: _handleLogin,
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      Helpers.showSnackBar(context, 'Reset password link sent to email!');
                    },
                    child: const Text(
                      'Forgot your password?',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    'or Login With',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSocialButton(
                        'assets/img/facebook.png',
                        'Facebook',
                            () => Helpers.showSnackBar(context, 'Facebook Login Selected'),
                      ),
                      const SizedBox(width: 24),
                      _buildSocialButton(
                        'assets/img/google.png',
                        'Google',
                            () => Helpers.showSnackBar(context, 'Google Login Selected'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an Account? ",
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.signUp);
                        },
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(String assetPath, String name, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 140,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              assetPath,
              width: 20,
              height: 20,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.login),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}