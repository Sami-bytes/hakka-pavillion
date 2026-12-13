import '../models/food_item.dart';

/// Menu inserted the first time the database is created.
const List<FoodItem> seedMenu = [
  // Appetizers
  FoodItem(name: 'Veg Spring Rolls', priceCents: 699),
  FoodItem(name: 'Chicken Pakora', priceCents: 1099),
  FoodItem(name: 'Chilli Paneer', priceCents: 1499),
  FoodItem(name: 'Honey Garlic Wings', priceCents: 1399),
  // Soups
  FoodItem(name: 'Hot and Sour Soup', priceCents: 599),
  FoodItem(name: 'Manchow Soup', priceCents: 599),
  FoodItem(name: 'Sweet Corn Chicken Soup', priceCents: 649),
  // Mains
  FoodItem(name: 'Chilli Chicken (Dry)', priceCents: 1699),
  FoodItem(name: 'Chilli Chicken (Gravy)', priceCents: 1699),
  FoodItem(name: 'Chicken Manchurian', priceCents: 1599),
  FoodItem(name: 'Gobi Manchurian', priceCents: 1399),
  FoodItem(name: 'Szechuan Beef', priceCents: 1799),
  FoodItem(name: 'Garlic Shrimp', priceCents: 1899),
  FoodItem(name: 'Lemon Chicken', priceCents: 1599),
  FoodItem(name: 'Hakka Chilli Fish', priceCents: 1749),
  // Noodles & Rice
  FoodItem(name: 'Veg Hakka Noodles', priceCents: 1199),
  FoodItem(name: 'Chicken Hakka Noodles', priceCents: 1399),
  FoodItem(name: 'Singapore Noodles', priceCents: 1349),
  FoodItem(name: 'Szechuan Fried Rice', priceCents: 1299),
  FoodItem(name: 'Egg Fried Rice', priceCents: 1099),
  // Desserts & Drinks
  FoodItem(name: 'Fried Ice Cream', priceCents: 699),
  FoodItem(name: 'Mango Lassi', priceCents: 499),
  FoodItem(name: 'Masala Chai', priceCents: 299),
  FoodItem(name: 'Soft Drink', priceCents: 249),
];