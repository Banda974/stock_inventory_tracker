// Renders the app with sample data and writes PNGs to docs/screenshots/.
// Not part of `flutter test` (which only runs test/); run it directly:
//   flutter test tool/screenshot_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stock_inventory_tracker/main.dart';
import 'package:stock_inventory_tracker/models/inventory_item.dart';
import 'package:stock_inventory_tracker/services/inventory_store.dart';
import 'package:stock_inventory_tracker/widgets/inventory_item_tile.dart';

import '../test/support/fake_inventory_repository.dart';

const String _fontDir = '/tmp/flutter/bin/cache/artifacts/material_fonts';

Future<void> loadFont(String family, List<String> files) async {
  final FontLoader loader = FontLoader(family);
  for (final String file in files) {
    final File font = File('$_fontDir/$file');
    if (!font.existsSync()) {
      continue;
    }
    final Uint8List bytes = font.readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  final RenderRepaintBoundary boundary =
      tester.renderObject(find.byKey(key)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    final Directory dir = Directory('docs/screenshots');
    dir.createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('capture inventory screenshots', (WidgetTester tester) async {
    await loadFont('Roboto', <String>[
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]);
    await loadFont('MaterialIcons', <String>['MaterialIcons-Regular.otf']);

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final InventoryStore store = InventoryStore(FakeInventoryRepository());
    await store.load();
    for (final InventoryItem item in <InventoryItem>[
      InventoryItem(id: '1', name: 'A4 paper (80 gsm)', quantity: 3, unitPrice: 85, lowStockThreshold: 10),
      InventoryItem(id: '2', name: 'Toner cartridge', quantity: 0, unitPrice: 1250, lowStockThreshold: 2),
      InventoryItem(id: '3', name: 'Stapler', quantity: 12, unitPrice: 45, lowStockThreshold: 3),
      InventoryItem(id: '4', name: 'Whiteboard markers', quantity: 8, unitPrice: 22.5, lowStockThreshold: 8),
      InventoryItem(id: '5', name: 'Shipping boxes', quantity: 120, unitPrice: 6.75, lowStockThreshold: 20),
    ]) {
      await store.addItem(item);
    }

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: InventoryApp(store: store)));
    await tester.pumpAndSettle();
    await capture(tester, key, 'inventory-home');

    await tester.tap(find.byType(InventoryItemTile).first);
    await tester.pumpAndSettle();
    await capture(tester, key, 'inventory-edit-item');
  });
}
