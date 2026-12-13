import 'order_plan_item.dart';

/// A saved order for one date, with a target budget and its selected items.
class OrderPlan {
  final int? id;
  final String date; // stored as yyyy-MM-dd so it sorts correctly as text
  final int targetCents;
  final List<OrderPlanItem> items;

  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCents,
    this.items = const [],
  });

  /// Items are NOT included: they live in their own table (order_plan_items).
  Map<String, Object?> toMap() => {
    'id': id,
    'date': date,
    'target_cents': targetCents,
  };

  factory OrderPlan.fromMap(Map<String, Object?> map, List<OrderPlanItem> items) =>
      OrderPlan(
        id: map['id'] as int,
        date: map['date'] as String,
        targetCents: map['target_cents'] as int,
        items: items,
      );

  /// Sum of all item prices in this plan.
  int get totalCents => items.fold(0, (sum, item) => sum + item.itemPriceCents);
}