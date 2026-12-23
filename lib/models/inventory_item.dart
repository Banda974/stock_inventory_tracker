import 'package:flutter/foundation.dart';

/// A single product held in stock.
///
/// An item is "low" when its [quantity] reaches [lowStockThreshold], and
/// "out of stock" when it hits zero. Both states are derived, never stored,
/// so they can never drift out of sync with the quantity.
@immutable
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lowStockThreshold,
  });

  /// Builds a new item with a generated id.
  factory InventoryItem.create({
    required String name,
    required int quantity,
    required double unitPrice,
    required int lowStockThreshold,
  }) {
    return InventoryItem(
      id: _generateId(),
      name: name,
      quantity: quantity,
      unitPrice: unitPrice,
      lowStockThreshold: lowStockThreshold,
    );
  }

  factory InventoryItem.fromJson(Map<String, Object?> json) {
    return InventoryItem(
      id: json['id']! as String,
      name: json['name']! as String,
      quantity: (json['quantity']! as num).toInt(),
      unitPrice: (json['unitPrice']! as num).toDouble(),
      lowStockThreshold: (json['lowStockThreshold']! as num).toInt(),
    );
  }

  final String id;
  final String name;
  final int quantity;
  final double unitPrice;
  final int lowStockThreshold;

  /// Quantity multiplied by the unit price.
  double get stockValue => quantity * unitPrice;

  bool get isOutOfStock => quantity == 0;

  bool get isLowStock => quantity <= lowStockThreshold;

  /// A 0-1 measure of how urgent a low-stock item is, used for sorting.
  /// Zero when the item is not low on stock.
  double get lowStockSeverity {
    if (!isLowStock) {
      return 0;
    }
    if (lowStockThreshold == 0) {
      return 1;
    }
    return 1 - (quantity / lowStockThreshold).clamp(0.0, 1.0);
  }

  InventoryItem copyWith({
    String? name,
    int? quantity,
    double? unitPrice,
    int? lowStockThreshold,
  }) {
    return InventoryItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'lowStockThreshold': lowStockThreshold,
    };
  }

  static int _idCounter = 0;

  /// Unique enough for a single device: microsecond clock plus a counter.
  static String _generateId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  @override
  bool operator ==(Object other) {
    return other is InventoryItem &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.unitPrice == unitPrice &&
        other.lowStockThreshold == lowStockThreshold;
  }

  @override
  int get hashCode => Object.hash(id, name, quantity, unitPrice, lowStockThreshold);

  @override
  String toString() {
    return 'InventoryItem(id: $id, name: $name, quantity: $quantity, '
        'unitPrice: $unitPrice, lowStockThreshold: $lowStockThreshold)';
  }
}
