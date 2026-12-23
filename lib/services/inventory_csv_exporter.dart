import 'package:flutter/services.dart';

import '../models/inventory_item.dart';

/// Turns the inventory into CSV and puts it on the clipboard.
///
/// Clipboard export keeps the app dependency-free: no file picker, no storage
/// plugin, and it works the same on Android and iOS.
class InventoryCsvExporter {
  const InventoryCsvExporter._();

  static const List<String> header = <String>[
    'name',
    'quantity',
    'unit_price',
    'low_stock_threshold',
    'stock_value',
    'status',
  ];

  static String toCsv(List<InventoryItem> items) {
    final StringBuffer buffer = StringBuffer()..writeln(header.join(','));
    for (final InventoryItem item in items) {
      buffer.writeln(<String>[
        escapeField(item.name),
        item.quantity.toString(),
        item.unitPrice.toStringAsFixed(2),
        item.lowStockThreshold.toString(),
        item.stockValue.toStringAsFixed(2),
        _status(item),
      ].join(','));
    }
    return buffer.toString();
  }

  static Future<void> copyToClipboard(String csv) {
    return Clipboard.setData(ClipboardData(text: csv));
  }

  /// RFC 4180 style escaping: wrap in quotes and double any inner quote when
  /// the value contains a comma, a quote or a line break.
  static String escapeField(String value) {
    final bool needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }

  static String _status(InventoryItem item) {
    if (item.isOutOfStock) {
      return 'out_of_stock';
    }
    if (item.isLowStock) {
      return 'low_stock';
    }
    return 'in_stock';
  }
}
