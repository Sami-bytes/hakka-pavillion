import 'package:flutter/material.dart';

import '../models/food_item.dart';

/// Dialog for adding a new food item or editing an existing one.
/// Returns the resulting FoodItem, or null if the user cancels.
class FoodItemDialog extends StatefulWidget {
  final FoodItem? existing; // null = add mode

  const FoodItemDialog({super.key, this.existing});

  @override
  State<FoodItemDialog> createState() => _FoodItemDialogState();
}

class _FoodItemDialogState extends State<FoodItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item == null ? '' : (item.priceCents / 100).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Enter a name' : null;

  String? _validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    if (price == null || price <= 0) return 'Enter a price above 0';
    return null;
  }

  /// Validates the form and returns the item to the caller.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cents = (double.parse(_priceController.text.trim()) * 100).round();
    Navigator.pop(
      context,
      FoodItem(
        id: widget.existing?.id,
        name: _nameController.text.trim(),
        priceCents: cents,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Food Item' : 'Edit Food Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.words,
              validator: _validateName,
            ),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixText: '\$ ',
              ),
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              validator: _validatePrice,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}