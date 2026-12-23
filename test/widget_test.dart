import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_inventory_tracker/main.dart';
import 'package:stock_inventory_tracker/services/inventory_repository.dart';
import 'package:stock_inventory_tracker/services/inventory_store.dart';
import 'package:stock_inventory_tracker/widgets/status_badge.dart';

Future<InventoryStore> buildStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final InventoryStore store = InventoryStore(SharedPreferencesInventoryRepository());
  await store.load();
  return store;
}

void main() {
  testWidgets('shows the empty state before anything is added', (WidgetTester tester) async {
    final InventoryStore store = await buildStore();
    await tester.pumpWidget(InventoryApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('No items yet'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('adding an item shows it in the list with a low-stock warning',
      (WidgetTester tester) async {
    final InventoryStore store = await buildStore();
    await tester.pumpWidget(InventoryApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Item name'), 'Printer paper');
    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '4');
    await tester.enterText(find.widgetWithText(TextFormField, 'Unit price'), '25.50');

    await tester.tap(find.widgetWithText(FilledButton, 'Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Printer paper'), findsOneWidget);
    expect(find.textContaining('102.00'), findsWidgets);
    expect(
      find.descendant(of: find.byType(StatusBadge), matching: find.text('Low stock')),
      findsOneWidget,
    );
    expect(
      find.text('1 item is at or below its low-stock threshold'),
      findsOneWidget,
    );
    expect(store.items.single.quantity, 4);
  });

  testWidgets('rejects an empty name', (WidgetTester tester) async {
    final InventoryStore store = await buildStore();
    await tester.pumpWidget(InventoryApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Required'), findsNWidgets(2));
  });
}
