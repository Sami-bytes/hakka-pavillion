
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../utils/date_format.dart';

/// Lets the user set a daily target cost, pick a date, and choose food items
/// without the total ever going over the target.
class OrderBuilderScreen extends StatefulWidget {
  const OrderBuilderScreen({super.key});

  @override
  State<OrderBuilderScreen> createState() => _OrderBuilderScreenState();
}

class _OrderBuilderScreenState extends State<OrderBuilderScreen> {
  final _targetController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  List<FoodItem>? _menu; // null while loading
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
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

    return Scaffold(
      appBar: AppBar(title: const Text('Plan an Order')),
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
        ],
      ),
    );
  }
}