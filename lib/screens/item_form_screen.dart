import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/inventory_item.dart';
import '../services/inventory_store.dart';
import '../utils/formatters.dart';

/// Add or edit a single inventory item.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.store, this.item});

  final InventoryStore store;

  /// Null when adding a new item.
  final InventoryItem? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final InventoryItem? item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item == null ? '' : item.quantity.toString(),
    );
    _priceController = TextEditingController(
      text: item == null ? '' : item.unitPrice.toStringAsFixed(2),
    );
    _thresholdController = TextEditingController(
      text: item == null ? '5' : item.lowStockThreshold.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String name = _nameController.text.trim();
    final int quantity = int.parse(_quantityController.text.trim());
    final double unitPrice = double.parse(_priceController.text.trim());
    final int threshold = int.parse(_thresholdController.text.trim());

    final InventoryItem? existing = widget.item;
    if (existing == null) {
      await widget.store.addItem(
        InventoryItem.create(
          name: name,
          quantity: quantity,
          unitPrice: unitPrice,
          lowStockThreshold: threshold,
        ),
      );
    } else {
      await widget.store.updateItem(
        existing.copyWith(
          name: name,
          quantity: quantity,
          unitPrice: unitPrice,
          lowStockThreshold: threshold,
        ),
      );
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit item' : 'New item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Item name',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateWholeNumber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Unit price',
                      suffixText: kCurrencyCode,
                      border: const OutlineInputBorder(),
                    ),
                    validator: _validatePrice,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _thresholdController,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Low-stock threshold',
                helperText: 'Warn me when the quantity drops to this number',
                border: OutlineInputBorder(),
              ),
              validator: _validateWholeNumber,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Save changes' : 'Add item'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Stock value is calculated automatically as quantity × unit price.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateWholeNumber(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Required';
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null || parsed < 0) {
      return 'Enter 0 or more';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Required';
    }
    final double? parsed = double.tryParse(text);
    if (parsed == null || parsed < 0) {
      return 'Enter 0 or more';
    }
    return null;
  }
}
