import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/inventory_item.dart';

/// Storage boundary for the inventory.
///
/// Keeping persistence behind an interface means the store can be tested with
/// an in-memory implementation and the app can swap storage later.
abstract class InventoryRepository {
  Future<List<InventoryItem>> loadItems();

  Future<void> saveItems(List<InventoryItem> items);
}

/// Stores the inventory as a JSON list in [SharedPreferences].
class SharedPreferencesInventoryRepository implements InventoryRepository {
  SharedPreferencesInventoryRepository({this.storageKey = _defaultKey});

  static const String _defaultKey = 'inventory_items_v1';

  final String storageKey;

  @override
  Future<List<InventoryItem>> loadItems() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return <InventoryItem>[];
    }
    return decodeItems(raw);
  }

  @override
  Future<void> saveItems(List<InventoryItem> items) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, encodeItems(items));
  }

  /// Decodes a stored JSON payload. Entries that cannot be read are skipped
  /// rather than losing the whole inventory.
  static List<InventoryItem> decodeItems(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return <InventoryItem>[];
    }
    if (decoded is! List) {
      return <InventoryItem>[];
    }
    final List<InventoryItem> items = <InventoryItem>[];
    for (final Object? entry in decoded) {
      if (entry is Map) {
        try {
          items.add(InventoryItem.fromJson(entry.cast<String, Object?>()));
        } on TypeError {
          continue;
        }
      }
    }
    return items;
  }

  static String encodeItems(List<InventoryItem> items) {
    return jsonEncode(items.map((InventoryItem item) => item.toJson()).toList());
  }
}
