
import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';

/// Expandable card showing a plan's date, totals, and its items.
class OrderPlanTile extends StatelessWidget {
  final OrderPlan plan;
  final bool initiallyExpanded;

  const OrderPlanTile({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: const Icon(Icons.receipt_long),
        title: Text(plan.date),
        subtitle: Text(
          '${plan.items.length} items · '
              '${formatCents(plan.totalCents)} of ${formatCents(plan.targetCents)}',
        ),
        children: [
          for (final item in plan.items)
            ListTile(
              dense: true,
              title: Text(item.itemName),
              trailing: Text(formatCents(item.itemPriceCents)),
            ),
        ],
      ),
    );
  }
}