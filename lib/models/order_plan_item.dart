/// One food item inside a saved order plan.
class OrderPlanItem {
  final int? id;
  final int? planId;
  final int? foodItemId; // becomes null if the menu item is later deleted
  final String itemName;
  final int itemPriceCents;

  const OrderPlanItem({
    this.id,
    this.planId,
    this.foodItemId,
    required this.itemName,
    required this.itemPriceCents,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'plan_id': planId,
    'food_item_id': foodItemId,
    'item_name': itemName,
    'item_price_cents': itemPriceCents,
  };

  factory OrderPlanItem.fromMap(Map<String, Object?> map) => OrderPlanItem(
    id: map['id'] as int,
    planId: map['plan_id'] as int,
    foodItemId: map['food_item_id'] as int?,
    itemName: map['item_name'] as String,
    itemPriceCents: map['item_price_cents'] as int,
  );
}