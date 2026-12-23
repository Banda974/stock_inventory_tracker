import 'package:flutter/foundation.dart';

import '../models/inventory_item.dart';
import 'inventory_repository.dart';

/// Holds the inventory in memory, keeps it sorted for display, and writes
/// every change back through the repository.
class InventoryStore extends ChangeNotifier {
  InventoryStore(this._repository);

  final InventoryRepository _repository;

  List<InventoryItem> _items = <InventoryItem>[];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// Items in display order: anything at or below its threshold first (the
  /// emptiest first), then everything else alphabetically.
  List<InventoryItem> get items {
    final List<InventoryItem> sorted = List<InventoryItem>.of(_items)..sort(compareForDisplay);
    return List<InventoryItem>.unmodifiable(sorted);
  }

  int get itemCount => _items.length;

  int get totalUnits =>
      _items.fold<int>(0, (int sum, InventoryItem item) => sum + item.quantity);

  double get totalStockValue => _items.fold<double>(
        0,
        (double sum, InventoryItem item) => sum + item.stockValue,
      );

  int get lowStockCount =>
      _items.where((InventoryItem item) => item.isLowStock).length;

  /// Display comparator, exposed so it can be tested directly.
  static int compareForDisplay(InventoryItem a, InventoryItem b) {
    if (a.isLowStock != b.isLowStock) {
      return a.isLowStock ? -1 : 1;
    }
    if (a.isLowStock && a.quantity != b.quantity) {
      return a.quantity.compareTo(b.quantity);
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _items = await _repository.loadItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(InventoryItem item) async {
    _items = <InventoryItem>[..._items, item];
    notifyListeners();
    await _persist();
  }

  Future<void> updateItem(InventoryItem item) async {
    _items = _items
        .map((InventoryItem existing) => existing.id == item.id ? item : existing)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> removeItem(String id) async {
    _items = _items.where((InventoryItem item) => item.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _repository.saveItems(_items);
}
