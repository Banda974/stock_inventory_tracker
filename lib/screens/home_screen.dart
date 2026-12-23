import 'package:material_ui/material_ui.dart';

import '../models/inventory_item.dart';
import '../services/inventory_csv_exporter.dart';
import '../services/inventory_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/inventory_item_tile.dart';
import '../widgets/inventory_summary.dart';
import '../widgets/low_stock_banner.dart';
import 'item_form_screen.dart';

/// Inventory list, totals and CSV export.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final InventoryStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock & Inventory'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _exportCsv(context),
            tooltip: 'Export CSV',
            icon: const Icon(Icons.ios_share_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? _) {
          if (store.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<InventoryItem> items = store.items;
          return Column(
            children: <Widget>[
              InventorySummary(store: store),
              if (store.lowStockCount > 0) LowStockBanner(count: store.lowStockCount),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No items yet',
                        message: 'Add your first product to start tracking '
                            'quantities, prices and low-stock warnings.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: items.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final InventoryItem item = items[index];
                          return InventoryItemTile(
                            item: item,
                            onTap: () => _openForm(context, item: item),
                            onDelete: () => _confirmDelete(context, item),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {InventoryItem? item}) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            ItemFormScreen(store: store, item: item),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(item == null ? 'Item added' : 'Item updated')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, InventoryItem item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete item?'),
          content: Text('"${item.name}" will be removed from the inventory.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed ?? false) {
      await store.removeItem(item.id);
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final List<InventoryItem> items = store.items;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing to export yet.')),
      );
      return;
    }
    final String csv = InventoryCsvExporter.toCsv(items);
    await InventoryCsvExporter.copyToClipboard(csv);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${items.length} rows copied to the clipboard as CSV'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _showCsvDialog(context, csv),
        ),
      ),
    );
  }

  void _showCsvDialog(BuildContext context, String csv) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ThemeData theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text('CSV export'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(
                csv,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () async {
                await InventoryCsvExporter.copyToClipboard(csv);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Copy again'),
            ),
          ],
        );
      },
    );
  }
}
