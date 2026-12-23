import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_inventory_tracker/models/inventory_item.dart';
import 'package:stock_inventory_tracker/services/inventory_csv_exporter.dart';
import 'package:stock_inventory_tracker/services/inventory_repository.dart';
import 'package:stock_inventory_tracker/services/inventory_store.dart';

import '../support/fake_inventory_repository.dart';

InventoryItem item(String id, String name, int quantity, double price, int threshold) {
  return InventoryItem(
    id: id,
    name: name,
    quantity: quantity,
    unitPrice: price,
    lowStockThreshold: threshold,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InventoryStore', () {
    test('surfaces low-stock items first, emptiest at the top', () async {
      final FakeInventoryRepository repository = FakeInventoryRepository(<InventoryItem>[
        item('1', 'Paper', 40, 10, 5),
        item('2', 'Toner', 2, 100, 5),
        item('3', 'Stapler', 9, 30, 5),
        item('4', 'Ink', 0, 80, 5),
      ]);
      final InventoryStore store = InventoryStore(repository);
      await store.load();

      expect(
        store.items.map((InventoryItem i) => i.name).toList(),
        <String>['Ink', 'Toner', 'Paper', 'Stapler'],
      );
      expect(store.lowStockCount, 2);
    });

    test('totals count, units and stock value', () async {
      final FakeInventoryRepository repository = FakeInventoryRepository(<InventoryItem>[
        item('1', 'Paper', 10, 12.5, 3),
        item('2', 'Toner', 2, 100, 3),
      ]);
      final InventoryStore store = InventoryStore(repository);
      await store.load();

      expect(store.itemCount, 2);
      expect(store.totalUnits, 12);
      expect(store.totalStockValue, 325.0);
    });

    test('add, update and delete are persisted', () async {
      final FakeInventoryRepository repository = FakeInventoryRepository();
      final InventoryStore store = InventoryStore(repository);
      await store.load();

      await store.addItem(item('1', 'Paper', 10, 12.5, 3));
      expect(repository.saveCount, 1);
      expect(repository.lastSaved.single.name, 'Paper');

      await store.updateItem(item('1', 'Paper A4', 2, 12.5, 3));
      expect(repository.saveCount, 2);
      expect(repository.lastSaved.single.name, 'Paper A4');
      expect(store.items.single.isLowStock, isTrue);

      await store.removeItem('1');
      expect(repository.saveCount, 3);
      expect(repository.lastSaved, isEmpty);
      expect(store.itemCount, 0);
    });
  });

  group('InventoryCsvExporter', () {
    test('writes a header and one row per item', () {
      final String csv = InventoryCsvExporter.toCsv(<InventoryItem>[
        item('1', 'Paper', 10, 12.5, 3),
        item('2', 'Toner', 1, 100, 3),
      ]);
      final List<String> lines = csv.trim().split('\n');

      expect(lines.first, 'name,quantity,unit_price,low_stock_threshold,stock_value,status');
      expect(lines[1], 'Paper,10,12.50,3,125.00,in_stock');
      expect(lines[2], 'Toner,1,100.00,3,100.00,low_stock');
      expect(lines.length, 3);
    });

    test('escapes commas, quotes and line breaks', () {
      expect(InventoryCsvExporter.escapeField('Paper, A4'), '"Paper, A4"');
      expect(InventoryCsvExporter.escapeField('12" ruler'), '"12"" ruler"');
      expect(InventoryCsvExporter.escapeField('plain'), 'plain');
    });
  });

  group('SharedPreferencesInventoryRepository', () {
    test('saves and reloads the inventory', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferencesInventoryRepository repository =
          SharedPreferencesInventoryRepository();

      await repository.saveItems(<InventoryItem>[
        item('1', 'Paper', 10, 12.5, 3),
        item('2', 'Ink', 0, 80, 1),
      ]);
      final List<InventoryItem> loaded = await repository.loadItems();

      expect(loaded.length, 2);
      expect(loaded.first.name, 'Paper');
      expect(loaded.last.isOutOfStock, isTrue);
    });

    test('ignores corrupted payloads instead of throwing', () {
      expect(SharedPreferencesInventoryRepository.decodeItems('not json'), isEmpty);
      expect(SharedPreferencesInventoryRepository.decodeItems('{"a":1}'), isEmpty);
    });
  });
}
