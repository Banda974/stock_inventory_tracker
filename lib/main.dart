import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/inventory_repository.dart';
import 'services/inventory_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final InventoryStore store = InventoryStore(
    SharedPreferencesInventoryRepository(),
  );
  await store.load();
  runApp(InventoryApp(store: store));
}

/// Root widget. The store is created once and passed down explicitly, so no
/// state-management package is needed.
class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key, required this.store});

  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock & Inventory',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomeScreen(store: store),
    );
  }
}
