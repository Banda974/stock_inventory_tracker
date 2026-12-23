# Stock & Inventory Tracker

A small Flutter app for keeping track of stock: what you have, what it is
worth, and what is about to run out.

## What it does

- Add, edit and delete items. Each item has a name, a quantity, a unit price
  and a low-stock threshold.
- The list is sorted so low-stock items surface at the top: out-of-stock items
  first, then the emptiest low-stock items, then everything else
  alphabetically.
- A warning banner appears as soon as any item is at or below its threshold,
  and each affected row carries a "Low stock" or "Out of stock" badge.
- The header shows the number of items, the total stock value
  (quantity × unit price, summed) and how many items need attention.
- Export the whole inventory as CSV. The CSV is copied to the clipboard and
  can be previewed in a dialog before you paste it into a spreadsheet.

## Screens

| Home | Item form |
| --- | --- |
| ![Home](docs/screenshots/inventory-home.png) | ![Item form](docs/screenshots/inventory-edit-item.png) |

| Screen | Purpose |
| --- | --- |
| Home | Totals, low-stock warning, sorted item list, CSV export |
| Item form | Add or edit an item, with validation on every field |

## Getting started

Requires Flutter 3.47 or newer (Dart 3.13+). Built and checked with
Flutter 3.50.4 / Dart 3.14.4.

```bash
flutter pub get
flutter run
```

Run the checks:

```bash
flutter analyze   # no issues
flutter test      # 15 tests, all passing
```

The screenshots above are regenerated with
`flutter test tool/screenshot_test.dart`, which renders the app with sample
data and writes PNGs into `docs/screenshots/`.

## Project structure

```
lib/
  main.dart                     App entry point, wires the store to the UI
  models/inventory_item.dart    Item model, derived stock value and status
  screens/                      Home list and add/edit form
  services/                     Persistence, in-memory store, CSV export
  theme/app_theme.dart          Material 3 theme
  utils/formatters.dart         Money and unit formatting
  widgets/                      Summary cards, list tile, banner, empty state
test/
  models/                       Model unit tests
  services/                     Store, CSV and storage tests
  widget_test.dart              Widget tests for the list and the form
tool/screenshot_test.dart       Renders docs/screenshots/ from sample data
docs/screenshots/               Screenshots used in this README
```

## Storage

The inventory is stored on the device as a JSON list in `shared_preferences`
under the key `inventory_items_v1`. Nothing leaves the device and there is no
backend. `InventoryRepository` is an interface, so a database or API could be
swapped in without touching the UI.

## CSV format

```
name,quantity,unit_price,low_stock_threshold,stock_value,status
Printer paper,4,25.50,5,102.00,low_stock
```

`status` is one of `in_stock`, `low_stock` or `out_of_stock`. Fields
containing a comma, a quote or a line break are quoted and inner quotes are
doubled, per RFC 4180.

## Dependencies

`flutter`, `material_ui` and `shared_preferences`. `material_ui` is the
Material 3 widget library that Flutter's own project template uses from 3.47
onward. There is no chart, state-management or formatting package: the store
is a `ChangeNotifier` read through `ListenableBuilder`, and number formatting
is a few lines of Dart.

## Notes

- The currency label is a single constant (`kCurrencyCode` in
  `lib/utils/formatters.dart`). Change it there to switch currency.
- Clipboard export was chosen over writing a file so the app needs no storage
  permission or extra plugin. Writing a `.csv` file would only need
  `path_provider` plus `File.writeAsString`.
