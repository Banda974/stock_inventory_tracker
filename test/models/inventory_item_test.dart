import 'package:flutter_test/flutter_test.dart';
import 'package:stock_inventory_tracker/models/inventory_item.dart';

void main() {
  group('InventoryItem', () {
    test('computes the stock value from quantity and unit price', () {
      const InventoryItem item = InventoryItem(
        id: 'a',
        name: 'Printer paper',
        quantity: 12,
        unitPrice: 25.5,
        lowStockThreshold: 5,
      );

      expect(item.stockValue, 306.0);
      expect(item.isLowStock, isFalse);
      expect(item.isOutOfStock, isFalse);
    });

    test('is low at exactly the threshold, not above it', () {
      InventoryItem at(int quantity) => InventoryItem(
            id: 'a',
            name: 'Toner',
            quantity: quantity,
            unitPrice: 10,
            lowStockThreshold: 5,
          );

      expect(at(6).isLowStock, isFalse);
      expect(at(5).isLowStock, isTrue);
      expect(at(0).isLowStock, isTrue);
      expect(at(0).isOutOfStock, isTrue);
      expect(at(1).isOutOfStock, isFalse);
    });

    test('survives a JSON round trip', () {
      const InventoryItem item = InventoryItem(
        id: 'id-1',
        name: 'A4 paper, 80gsm',
        quantity: 3,
        unitPrice: 120.75,
        lowStockThreshold: 4,
      );

      final InventoryItem restored = InventoryItem.fromJson(item.toJson());

      expect(restored, item);
      expect(restored.stockValue, item.stockValue);
    });

    test('copyWith keeps the id and only changes what is passed', () {
      const InventoryItem item = InventoryItem(
        id: 'id-1',
        name: 'Stapler',
        quantity: 7,
        unitPrice: 40,
        lowStockThreshold: 2,
      );

      final InventoryItem updated = item.copyWith(quantity: 1);

      expect(updated.id, 'id-1');
      expect(updated.name, 'Stapler');
      expect(updated.quantity, 1);
      expect(updated.unitPrice, 40);
      expect(updated.isLowStock, isTrue);
    });

    test('create generates unique ids', () {
      final InventoryItem first = InventoryItem.create(
        name: 'Glue',
        quantity: 1,
        unitPrice: 5,
        lowStockThreshold: 1,
      );
      final InventoryItem second = InventoryItem.create(
        name: 'Glue',
        quantity: 1,
        unitPrice: 5,
        lowStockThreshold: 1,
      );

      expect(first.id, isNotEmpty);
      expect(first.id, isNot(second.id));
    });
  });
}
