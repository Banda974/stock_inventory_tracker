import 'package:stock_inventory_tracker/models/inventory_item.dart';
import 'package:stock_inventory_tracker/services/inventory_repository.dart';

/// In-memory repository used by the tests. [saveCount] and [lastSaved] let a
/// test assert that a change was actually persisted.
class FakeInventoryRepository implements InventoryRepository {
  FakeInventoryRepository([List<InventoryItem>? initial])
      : _items = List<InventoryItem>.of(initial ?? <InventoryItem>[]);

  List<InventoryItem> _items;
  int saveCount = 0;

  List<InventoryItem> get lastSaved => List<InventoryItem>.unmodifiable(_items);

  @override
  Future<List<InventoryItem>> loadItems() async => List<InventoryItem>.of(_items);

  @override
  Future<void> saveItems(List<InventoryItem> items) async {
    _items = List<InventoryItem>.of(items);
    saveCount++;
  }
}
