
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/date_format.dart';
import '../widgets/order_plan_tile.dart';

/// Lets the user look up the plan for a specific date and browse all plans.
class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  List<OrderPlan>? _plans; // null while loading
  DateTime? _queryDate; // null until the user searches
  OrderPlan? _queryResult; // null if nothing found for _queryDate

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final plans = await DatabaseHelper.instance.getAllOrderPlans();
    if (!mounted) return;
    setState(() => _plans = plans);
  }

  /// Asks for a date and looks up the plan saved for it.
  Future<void> _queryByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return; // user cancelled

    final plan =
    await DatabaseHelper.instance.getOrderPlanByDate(toDbDate(picked));
    if (!mounted) return;
    setState(() {
      _queryDate = picked;
      _queryResult = plan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final plans = _plans;
    final headingStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Plans')),
      body: plans == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Find a plan by date', style: headingStyle),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _queryByDate,
            icon: const Icon(Icons.search),
            label: Text(_queryDate == null
                ? 'Pick a date'
                : 'Date: ${toDbDate(_queryDate!)}'),
          ),
          if (_queryDate != null) ...[
            const SizedBox(height: 8),
            _queryResult != null
                ? OrderPlanTile(
              plan: _queryResult!,
              initiallyExpanded: true,
            )
                : Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(
                  'No order plan found for ${toDbDate(_queryDate!)}',
                ),
              ),
            ),
          ],
          const Divider(height: 32),
          Text('All plans (newest first)', style: headingStyle),
          const SizedBox(height: 8),
          if (plans.isEmpty)
            const Text('No order plans saved yet.')
          else
            ...plans.map((plan) => OrderPlanTile(plan: plan)),
        ],
      ),
    );
  }
}