import '../models/food_item.dart';

/// Menu categories used to group items in the UI.
class MenuCategory {
  MenuCategory._();

  static const String entrees = 'Entrees';
  static const String proteins = 'Proteins & Extras';
  static const String sides = 'Sides';
  static const String drinks = 'Drinks';

  static const List<String> all = [entrees, proteins, sides, drinks];
}

/// Menu items inserted when the database is first created.
const List<FoodItem> seedFoodItems = [
  FoodItem(
    name: 'Chicken Burrito',
    category: MenuCategory.entrees,
    cost: 12.45,
  ),
  FoodItem(name: 'Steak Burrito', category: MenuCategory.entrees, cost: 14.25),
  FoodItem(
    name: 'Barbacoa Burrito Bowl',
    category: MenuCategory.entrees,
    cost: 14.25,
  ),
  FoodItem(
    name: 'Carnitas Burrito Bowl',
    category: MenuCategory.entrees,
    cost: 13.15,
  ),
  FoodItem(
    name: 'Sofritas Burrito Bowl',
    category: MenuCategory.entrees,
    cost: 12.45,
  ),
  FoodItem(
    name: 'Chicken Tacos (3)',
    category: MenuCategory.entrees,
    cost: 11.95,
  ),
  FoodItem(
    name: 'Steak Quesadilla',
    category: MenuCategory.entrees,
    cost: 14.85,
  ),
  FoodItem(name: 'Veggie Salad', category: MenuCategory.entrees, cost: 11.25),
  FoodItem(
    name: 'Kid\'s Build Your Own',
    category: MenuCategory.entrees,
    cost: 7.25,
  ),
  FoodItem(name: 'Extra Chicken', category: MenuCategory.proteins, cost: 4.15),
  FoodItem(name: 'Extra Steak', category: MenuCategory.proteins, cost: 5.25),
  FoodItem(
    name: 'Side of Guacamole',
    category: MenuCategory.proteins,
    cost: 3.45,
  ),
  FoodItem(
    name: 'Side of Queso Blanco',
    category: MenuCategory.proteins,
    cost: 2.95,
  ),
  FoodItem(
    name: 'Side of Sour Cream',
    category: MenuCategory.proteins,
    cost: 1.25,
  ),
  FoodItem(name: 'Chips', category: MenuCategory.sides, cost: 2.35),
  FoodItem(name: 'Chips & Guacamole', category: MenuCategory.sides, cost: 5.75),
  FoodItem(
    name: 'Chips & Queso Blanco',
    category: MenuCategory.sides,
    cost: 5.25,
  ),
  FoodItem(
    name: 'Chips & Tomatillo Salsa',
    category: MenuCategory.sides,
    cost: 3.45,
  ),
  FoodItem(
    name: 'Large Chips & Guacamole',
    category: MenuCategory.sides,
    cost: 8.95,
  ),
  FoodItem(name: 'Fountain Drink', category: MenuCategory.drinks, cost: 3.05),
  FoodItem(name: 'Lemonade', category: MenuCategory.drinks, cost: 3.65),
  FoodItem(name: 'Agua Fresca', category: MenuCategory.drinks, cost: 3.95),
  FoodItem(name: 'Bottled Water', category: MenuCategory.drinks, cost: 2.45),
  FoodItem(name: 'Mexican Soda', category: MenuCategory.drinks, cost: 3.85),
];
