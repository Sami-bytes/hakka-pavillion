import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/date_format.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/order_plan_tile.dart';
import 'order_builder_screen.dart';

/// Lets the user look up the plan for a date, browse all plans,
/// and add, edit, or delete plans.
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
    _refresh();
  }

  /// Reloads the list and re-runs the date query so both show the latest data.
  Future<void> _refresh() async {
    final plans = await DatabaseHelper.instance.getAllOrderPlans();
    final queryDate = _queryDate;
    final queryResult = queryDate == null
        ? null
        : await DatabaseHelper.instance.getOrderPlanByDate(toDbDate(queryDate));
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _queryResult = queryResult;
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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

  /// Opens the order builder to create a new plan, then refreshes.
  Future<void> _newPlan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OrderBuilderScreen()),
    );
    _refresh();
  }

  /// Opens the order builder in edit mode for [plan].
  Future<void> _editPlan(OrderPlan plan) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => OrderBuilderScreen(existingPlan: plan),
      ),
    );
    if (changed == true) {
      await _refresh();
      _showMessage('Order plan updated.');
    }
  }

  Future<void> _deletePlan(OrderPlan plan) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete plan for ${plan.date}?',
      message: 'This removes the plan and all ${plan.items.length} of its items.',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteOrderPlan(plan.id!);
    await _refresh();
    _showMessage('Deleted the plan for ${plan.date}.');
  }

  /// Builds a tile with Edit/Delete wired up for [plan].
  Widget _planTile(OrderPlan plan, {bool expanded = false}) => OrderPlanTile(
    key: ValueKey('${plan.id}-$expanded'),
    plan: plan,
    initiallyExpanded: expanded,
    onEdit: () => _editPlan(plan),
    onDelete: () => _deletePlan(plan),
  );

  @override
  Widget build(BuildContext context) {
    final plans = _plans;
    final headingStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Plans')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newPlan,
        icon: const Icon(Icons.add),
        label: const Text('New Plan'),
      ),
      body: plans == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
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
                ? _planTile(_queryResult!, expanded: true)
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
            ...plans.map(_planTile),
        ],
      ),
    );
  }
}