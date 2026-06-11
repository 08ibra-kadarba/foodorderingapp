import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/category_card.dart';
import '../../core/widgets/food_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/food_provider.dart';
import '../../providers/order_provider.dart';
import '../../routes/app_routes.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';
import '../../models/category_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  // Profile Form Controllers
  final _profileFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FoodProvider>(context, listen: false).loadFoodData();
      Provider.of<OrderProvider>(context, listen: false).loadOrders();
      _syncProfileFields();
    });
  }

  void _syncProfileFields() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameController.text = auth.userProfile['name'] ?? '';
    _emailController.text = auth.userProfile['email'] ?? '';
    _phoneController.text = auth.userProfile['phone'] ?? '';
    _addressController.text = auth.userProfile['address'] ?? '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    if (index == 3) {
      _syncProfileFields();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // App Bar containing greeting and shopping cart badge
  PreferredSizeWidget _buildAppBar() {
    final auth = Provider.of<AuthProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final userName = auth.userProfile['name']?.split(' ').first ?? 'Sihaam';

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good morning $userName!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Delivering to Mogadishu',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: Image.asset(
                'assets/img/shopping_cart.png',
                width: 24,
                height: 24,
                color: AppColors.primaryText,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.shopping_cart_outlined),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.cart);
              },
            ),
            if (cart.totalItemsCount > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '${cart.totalItemsCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // Router for bottom tabs
  Widget _buildBody() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildMenuTab();
      case 2:
        return _buildOffersTab();
      case 3:
        return _buildProfileTab();
      case 4:
        return _buildMoreTab();
      default:
        return _buildHomeTab();
    }
  }

  // BOTTOM NAVIGATION BAR
  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _selectedTabIndex,
      onTap: _onTabTapped,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.placeholderText,
      selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      backgroundColor: Colors.white,
      elevation: 12,
      items: [
        BottomNavigationBarItem(
          icon: _buildTabIcon('assets/img/tab_home.png', Icons.home_outlined, 0),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: _buildTabIcon('assets/img/tab_menu.png', Icons.menu_book_outlined, 1),
          label: 'Menu',
        ),
        BottomNavigationBarItem(
          icon: _buildTabIcon('assets/img/tab_offer.png', Icons.local_offer_outlined, 2),
          label: 'Offers',
        ),
        BottomNavigationBarItem(
          icon: _buildTabIcon('assets/img/tab_profile.png', Icons.person_outline, 3),
          label: 'Profile',
        ),
        BottomNavigationBarItem(
          icon: _buildTabIcon('assets/img/tab_more.png', Icons.more_horiz_outlined, 4),
          label: 'More',
        ),
      ],
    );
  }

  Widget _buildTabIcon(String assetPath, IconData fallback, int index) {
    final isSelected = _selectedTabIndex == index;
    return Image.asset(
      assetPath,
      width: 24,
      height: 24,
      color: isSelected ? AppColors.primary : AppColors.placeholderText,
      errorBuilder: (context, error, stackTrace) => Icon(
        fallback,
        color: isSelected ? AppColors.primary : AppColors.placeholderText,
      ),
    );
  }

  // ================= TAB 1: HOME =================
  Widget _buildHomeTab() {
    final foodProv = Provider.of<FoodProvider>(context);

    if (foodProv.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            // Search Bar
            _buildSearchBar(foodProv),
            const SizedBox(height: 24),
            // Categories Horizontal scroll
            const Text(
              'Browse Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 16),
            _buildCategoriesSection(foodProv),
            const SizedBox(height: 24),
            // Popular Foods Horizontal List
            const Text(
              'Popular Dishes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 16),
            _buildPopularSection(foodProv),
            const SizedBox(height: 24),
            // General Items List matching selected categories
            Text(
              foodProv.selectedCategory == 'All' ? 'All Foods' : '${foodProv.selectedCategory} Menu',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 16),
            _buildFilteredFoodsSection(foodProv),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(FoodProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(28),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => provider.setSearchQuery(val),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14),
            child: Image.asset(
              'assets/img/search.png',
              width: 18,
              height: 18,
              color: AppColors.secondaryText,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.search),
            ),
          ),
          hintText: 'Search food or descriptions...',
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(FoodProvider provider) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            final isAllSelected = provider.selectedCategory == 'All';
            return CategoryCard(
              category: CategoryModel(id: 'all', name: 'All', image: ''),
              isSelected: isAllSelected,
              onTap: () => provider.setSelectedCategory('All'),
            );
          }
          final category = provider.categories[index - 1];
          return CategoryCard(
            category: category,
            isSelected: provider.selectedCategory == category.name,
            onTap: () => provider.setSelectedCategory(category.name),
          );
        },
      ),
    );
  }

  Widget _buildPopularSection(FoodProvider provider) {
    final popular = provider.popularFoods;
    if (popular.isEmpty) return const Text('No popular dishes.');

    return SizedBox(
      height: 230,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: popular.length,
        itemBuilder: (context, index) {
          final food = popular[index];
          return FoodCard(
            food: food,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.foodDetails, arguments: food);
            },
          );
        },
      ),
    );
  }

  Widget _buildFilteredFoodsSection(FoodProvider provider) {
    final filtered = provider.filteredFoods;
    if (filtered.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('No food items found matching criteria.')),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final food = filtered[index];
        return FoodCard(
          food: food,
          isHorizontal: true,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.foodDetails, arguments: food);
          },
        );
      },
    );
  }

  // ================= TAB 2: MENU =================
  Widget _buildMenuTab() {
    final foodProv = Provider.of<FoodProvider>(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Browse Menu',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 16),
            // Show category list cards
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: foodProv.categories.length,
              itemBuilder: (context, index) {
                final category = foodProv.categories[index];
                return GestureDetector(
                  onTap: () {
                    foodProv.setSelectedCategory(category.name);
                    setState(() {
                      _selectedTabIndex = 0; // jump back to Home and filter
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            top: -10,
                            bottom: -10,
                            width: 140,
                            child: Transform.rotate(
                              angle: 0.1,
                              child: Image.asset(
                                category.image,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.95),
                                    Colors.white.withOpacity(0.7),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.4, 0.6, 1.0],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  category.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${category.itemCount} items',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= TAB 3: OFFERS =================
  Widget _buildOffersTab() {
    final foodProv = Provider.of<FoodProvider>(context);
    final offers = foodProv.offerFoods;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Latest Offers',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryText),
            ),
            const SizedBox(height: 6),
            const Text(
              'Find discounts and promotions on your favorite meals!',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 20),
            if (offers.isEmpty)
              const Center(child: Text('No active offers at the moment.'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: offers.length,
                itemBuilder: (context, index) {
                  final food = offers[index];
                  return FoodCard(
                    food: food,
                    isHorizontal: true,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.foodDetails, arguments: food);
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  // ================= TAB 4: PROFILE =================
  Widget _buildProfileTab() {
    final auth = Provider.of<AuthProvider>(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: _profileFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              // Profile Circle
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 54,
                    backgroundColor: Color(0xFFF2F2F2),
                    child: Icon(Icons.person, size: 64, color: AppColors.placeholderText),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _nameController,
                hintText: AppStrings.name,
                validator: (val) => Validators.validateRequired(val, 'Name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                hintText: AppStrings.email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                hintText: AppStrings.phone,
                keyboardType: TextInputType.phone,
                validator: Validators.validatePhone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                hintText: AppStrings.address,
                validator: (val) => Validators.validateRequired(val, 'Address'),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Save Changes',
                isLoading: auth.isLoading,
                onPressed: () async {
                  if (_profileFormKey.currentState!.validate()) {
                    final success = await auth.updateProfile(
                      name: _nameController.text.trim(),
                      email: _emailController.text.trim(),
                      phone: _phoneController.text.trim(),
                      address: _addressController.text.trim(),
                    );
                    if (mounted && success) {
                      Helpers.showSnackBar(context, 'Profile updated successfully!');
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= TAB 5: MORE =================
  Widget _buildMoreTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            _buildMoreItem(
              'assets/img/more_payment.png',
              Icons.credit_card,
              'Payment Details',
              () => Helpers.showSnackBar(context, 'Payment accounts placeholder'),
            ),
            _buildMoreItem(
              'assets/img/more_my_order.png',
              Icons.shopping_bag_outlined,
              'My Orders',
              () => Navigator.pushNamed(context, AppRoutes.orders),
            ),
            _buildMoreItem(
              'assets/img/more_notification.png',
              Icons.notifications_none,
              'Notifications',
              () => Helpers.showSnackBar(context, 'Notifications placeholder'),
            ),
            _buildMoreItem(
              'assets/img/more_inbox.png',
              Icons.mail_outline,
              'Inbox',
              () => Helpers.showSnackBar(context, 'Inbox messages placeholder'),
            ),
            _buildMoreItem(
              'assets/img/more_info.png',
              Icons.info_outline,
              'About Us',
              () => Helpers.showSnackBar(context, 'MealMonkey Food Delivery v1.0.0'),
            ),
            const SizedBox(height: 30),
            CustomButton(
              text: 'Sign Out',
              backgroundColor: const Color(0xFFF2F2F2),
              textColor: AppColors.primaryText,
              onPressed: () async {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                await auth.logout();
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreItem(String assetPath, IconData fallback, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFFD2D2D2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              assetPath,
              width: 18,
              height: 18,
              errorBuilder: (context, error, stackTrace) => Icon(fallback, color: AppColors.primaryText),
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        trailing: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.secondaryText),
        ),
      ),
    );
  }
}
