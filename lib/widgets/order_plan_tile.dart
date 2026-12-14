import 'package:flutter/material.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';

/// Expandable card showing a plan's date, totals, and items,
/// with optional Edit and Delete actions.
class OrderPlanTile extends StatelessWidget {
  final OrderPlan plan;
  final bool initiallyExpanded;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const OrderPlanTile({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
    this.onEdit,
    this.onDelete,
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
              subtitle: item.foodItemId == null
                  ? const Text('No longer on the menu')
                  : null,
              trailing: Text(formatCents(item.itemPriceCents)),
            ),
          if (onEdit != null || onDelete != null)
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4),
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}