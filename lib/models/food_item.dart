/// A menu item. Price is stored in cents
class FoodItem {
  final int? id; // null until SQLite assigns one
  final String name;
  final int priceCents;

  const FoodItem({this.id, required this.name, required this.priceCents});

  /// Converts this item to a database row.
  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'price_cents': priceCents,
  };

  /// Builds a FoodItem from a database row.
  factory FoodItem.fromMap(Map<String, Object?> map) => FoodItem(
    id: map['id'] as int,
    name: map['name'] as String,
    priceCents: map['price_cents'] as int,
  );

  /// Price formatted for display, e.g. 1299 -> "$12.99".
  String get priceLabel => formatCents(priceCents);
}

/// Formats an amount in cents as dollars, e.g. 1299 -> "$12.99".
String formatCents(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';