import '../../models/category_model.dart';
import '../../models/food_model.dart';

class ApiService {
  Future<List<CategoryModel>> fetchCategories() async {
    // Artificial delay to simulate network call
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      CategoryModel(id: '1', name: 'Offers', image: 'assets/img/cat_offer.png', itemCount: 3),
      CategoryModel(id: '2', name: 'Sri Lankan', image: 'assets/img/cat_sri.png', itemCount: 2),
      CategoryModel(id: '3', name: 'Italian', image: 'assets/img/cat_3.png', itemCount: 1),
      CategoryModel(id: '4', name: 'Desserts', image: 'assets/img/cat_4.png', itemCount: 4),
    ];
  }

  Future<List<FoodModel>> fetchFoods() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      // Offers
      FoodModel(
        id: '101',
        name: 'Cafe de Noir Coffee',
        image: 'assets/img/offer_1.png',
        description: 'A rich and creamy iced blend coffee, perfectly balanced with sweet espresso notes, whipped cream, and chocolate drizzle on top.',
        price: 15.00,
        discountPrice: 10.00,
        rating: 4.8,
        reviewsCount: 124,
        category: 'Offers',
        isPopular: true,
        isOffer: true,
      ),
      FoodModel(
        id: '102',
        name: 'Tandoori Chicken Pizza',
        image: 'assets/img/offer_2.png',
        description: 'Spicy tandoori chicken chunks topped with bell peppers, red onions, jalapeños, and fresh mozzarella cheese on a wood-fired sourdough crust.',
        price: 20.00,
        discountPrice: 15.00,
        rating: 4.6,
        reviewsCount: 88,
        category: 'Offers',
        isOffer: true,
      ),
      FoodModel(
        id: '103',
        name: 'Crispy Chicken Burger',
        image: 'assets/img/offer_3.png',
        description: 'Juicy buttermilk-fried chicken breast, crisp lettuce, fresh pickles, and our signature spicy house sauce served on a toasted brioche bun.',
        price: 12.00,
        discountPrice: 8.00,
        rating: 4.7,
        reviewsCount: 230,
        category: 'Offers',
        isPopular: true,
        isOffer: true,
      ),
      // Sri Lankan
      FoodModel(
        id: '201',
        name: 'Spicy Kottu Roti',
        image: 'assets/img/item_1.png',
        description: 'A traditional Sri Lankan street food delicacy made of shredded flatbread (parotta), stir-fried with rich vegetables, eggs, spices, and chicken curry.',
        price: 12.50,
        rating: 4.5,
        reviewsCount: 45,
        category: 'Sri Lankan',
        isPopular: true,
      ),
      FoodModel(
        id: '202',
        name: 'Special Rice and Curry',
        image: 'assets/img/item_2.png',
        description: 'A hearty portion of fragrant red rice served with chicken curry, dhal curry, beetroot salad, coconut sambal, and crispy papadums.',
        price: 14.00,
        rating: 4.4,
        reviewsCount: 32,
        category: 'Sri Lankan',
      ),
      // Italian
      FoodModel(
        id: '301',
        name: 'Pasta Carbonara',
        image: 'assets/img/item_3.png',
        description: 'Authentic Italian spaghetti tossed with crispy pancetta, rich egg yolk emulsion, freshly cracked black pepper, and generous Pecorino Romano cheese.',
        price: 16.00,
        rating: 4.6,
        reviewsCount: 95,
        category: 'Italian',
        isPopular: true,
      ),
      // Desserts
      FoodModel(
        id: '401',
        name: 'Chocolate Lava Cake',
        image: 'assets/img/dess_1.png',
        description: 'Decadent dark chocolate sponge cake with a warm, molten, liquid chocolate center. Served with a scoop of premium vanilla bean gelato.',
        price: 8.00,
        rating: 4.9,
        reviewsCount: 310,
        category: 'Desserts',
        isPopular: true,
      ),
      FoodModel(
        id: '402',
        name: 'Strawberry Cheesecake',
        image: 'assets/img/dess_2.png',
        description: 'Classic creamy New York-style cheesecake on a buttery graham cracker crust, topped with fresh glaze, strawberries, and mint.',
        price: 9.50,
        rating: 4.7,
        reviewsCount: 142,
        category: 'Desserts',
      ),
      FoodModel(
        id: '403',
        name: 'Gourmet Apple Crumble',
        image: 'assets/img/dess_3.png',
        description: 'Warm spiced caramelized apples baked underneath a golden, crunchy oat crumble topping. Best served warm.',
        price: 7.50,
        rating: 4.5,
        reviewsCount: 64,
        category: 'Desserts',
      ),
      FoodModel(
        id: '404',
        name: 'Vanilla Panna Cotta',
        image: 'assets/img/dess_4.png',
        description: 'Silky smooth, eggless vanilla bean custard topped with a sweet raspberry coulis and fresh forest berries.',
        price: 8.50,
        rating: 4.8,
        reviewsCount: 77,
        category: 'Desserts',
      ),
    ];
  }
}
