import 'dart:typed_data';

import 'package:hive/hive.dart';
import 'package:smart_grocery/features/inventory/domain/models/food_removal_event.dart';
import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';

/// Opens Alec's `inventory` and `food_history` Hive boxes in memory, so tests
/// that save through `inventoryProvider` work without touching the disk. Call
/// in `setUp`, and [closeTestInventoryBox] in `tearDown` so each test starts
/// empty.
Future<void> openTestInventoryBox() async {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(InventoryItemAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(StorageLocationAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(PackageAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(FoodItemOutcomeAdapter());
  }
  if (!Hive.isAdapterRegistered(10)) {
    Hive.registerAdapter(FoodRemovalEventAdapter());
  }
  await Hive.openBox<InventoryItem>('inventory', bytes: Uint8List(0));
  await Hive.openBox<FoodRemovalEvent>('food_history', bytes: Uint8List(0));
}

Future<void> closeTestInventoryBox() async {
  await Hive.box<InventoryItem>('inventory').close();
  await Hive.box<FoodRemovalEvent>('food_history').close();
}
