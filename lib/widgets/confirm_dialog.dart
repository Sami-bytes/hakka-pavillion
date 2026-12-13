
import 'package:flutter/material.dart';

/// Shows a delete confirmation dialog. Returns true only if the user confirms.
Future<bool> confirmDelete(
    BuildContext context, {
      required String title,
      required String message,
    }) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false; // tapping outside the dialog returns null
}