import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../models/order_plan_item.dart';
import '../utils/date_format.dart';

/// Lets the user set a daily target cost, pick a date, and choose food items
/// without the total ever going over the target, then save it as a plan.
/// If [existingPlan] is given, the screen edits that plan instead.
class OrderBuilderScreen extends StatefulWidget {
  final OrderPlan? existingPlan;

  const OrderBuilderScreen({super.key, this.existingPlan});

  @override
  State<OrderBuilderScreen> createState() => _OrderBuilderScreenState();
}

class _OrderBuilderScreenState extends State<OrderBuilderScreen> {
  final _targetController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  List<FoodItem>? _menu; // null while loading
  final Set<int> _selectedIds = {};
  bool _saving = false;

  bool get _isEditing => widget.existingPlan != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      // Pre-fill the form with the plan being edited.
      _targetController.text = (plan.targetCents / 100).toStringAsFixed(2);
      _selectedDate = DateTime.parse(plan.date);
      _selectedIds.addAll(
        plan.items.map((item) => item.foodItemId).whereType<int>(),
      );
    }
    _loadMenu();
  }

  @override
  void dispose() {
    _targetController.dispose(); // controllers hold resources; always release them
    super.dispose();
  }

  Future<void> _loadMenu() async {
    final items = await DatabaseHelper.instance.getFoodItems();
    if (!mounted) return; // user may have left the screen while we waited
    setState(() => _menu = items);
  }

  /// Target in cents, or null if the field is empty or invalid.
  int? get _targetCents {
    final value = double.tryParse(_targetController.text.trim());
    if (value == null || value <= 0) return null;
    return (value * 100).round();
  }

  List<FoodItem> get _selectedItems =>
      (_menu ?? []).where((item) => _selectedIds.contains(item.id)).toList();

  int get _totalCents =>
      _selectedItems.fold(0, (sum, item) => sum + item.priceCents);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  /// Selects or deselects an item, refusing any selection that would
  /// push the total over the target cost.
  void _toggleItem(FoodItem item, bool selected) {
    if (!selected) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }
    final target = _targetCents;
    if (target == null) {
      _showMessage('Enter a target cost first.');
      return;
    }
    final newTotal = _totalCents + item.priceCents;
    if (newTotal > target) {
      _showMessage(
        'Can\'t add ${item.name} (${item.priceLabel}): total would be '
            '${formatCents(newTotal)}, over your ${formatCents(target)} target.',
      );
      return;
    }
    setState(() => _selectedIds.add(item.id!));
  }

  /// Validates the selection, then saves a new plan or updates the edited one.
  Future<void> _savePlan() async {
    final target = _targetCents;
    if (target == null) {
      _showMessage('Enter a target cost first.');
      return;
    }
    if (_selectedIds.isEmpty) {
      _showMessage('Select at least one item.');
      return;
    }
    if (_totalCents > target) {
      _showMessage('Total is over the target. Remove items or raise the target.');
      return;
    }

    // Snapshot each item's name and price at the moment of saving.
    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      date: toDbDate(_selectedDate),
      targetCents: target,
      items: _selectedItems
          .map((item) => OrderPlanItem(
        foodItemId: item.id,
        itemName: item.name,
        itemPriceCents: item.priceCents,
      ))
          .toList(),
    );

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        final updated = await DatabaseHelper.instance.updateOrderPlan(plan);
        if (!mounted) return;
        if (updated) {
          Navigator.pop(context, true); // tell the plans screen to refresh
        } else {
          _showMessage('Another plan already exists for ${plan.date}.');
        }
        return;
      }

      final replaced = await DatabaseHelper.instance.saveOrderPlan(plan);
      if (!mounted) return;
      _showMessage(replaced
          ? 'Updated the existing plan for ${plan.date}.'
          : 'Saved order plan for ${plan.date}.');
      setState(() => _selectedIds.clear());
    } catch (e) {
      if (mounted) _showMessage('Could not save the plan: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Text for the running-total bar.
  String _summaryText(int? target) {
    final total = formatCents(_totalCents);
    if (target == null) return 'Selected: $total  ·  Enter a target to start';
    if (_totalCents > target) {
      return 'Selected: $total  ·  Over target by ${formatCents(_totalCents - target)}';
    }
    return 'Selected: $total of ${formatCents(target)}  ·  '
        'Remaining: ${formatCents(target - _totalCents)}';
  }

  @override
  Widget build(BuildContext context) {
    final menu = _menu;
    final target = _targetCents;
    final overTarget = target != null && _totalCents > target;
    final colors = Theme.of(context).colorScheme;
    final saveLabel = _isEditing ? 'Update Order Plan' : 'Save Order Plan';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Order Plan' : 'Plan an Order'),
      ),
      body: menu == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _targetController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Target cost per day',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}), // refresh the totals
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text('Date: ${toDbDate(_selectedDate)}'),
            trailing: TextButton(
              onPressed: _pickDate,
              child: const Text('Change'),
            ),
          ),
          Container(
            width: double.infinity,
            color: overTarget ? colors.errorContainer : colors.primaryContainer,
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              _summaryText(target),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final item = menu[index];
                return CheckboxListTile(
                  title: Text(item.name),
                  subtitle: Text(item.priceLabel),
                  value: _selectedIds.contains(item.id),
                  onChanged: (checked) =>
                      _toggleItem(item, checked ?? false),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _savePlan,
                  icon: const Icon(Icons.save),
                  label: Text(_saving ? 'Saving...' : saveLabel),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}