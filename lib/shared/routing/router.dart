
import 'package:go_router/go_router.dart';
import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';
import 'package:smart_grocery/features/inventory/ui/screens/edit_item_screen.dart';
import 'package:smart_grocery/features/inventory/ui/screens/inventory_screen.dart';
import 'package:smart_grocery/features/add_item/ui/screens/add_item_screen.dart';
import 'package:smart_grocery/features/add_item/ui/screens/manually_add_item_screen.dart';
import 'package:smart_grocery/features/add_item/ui/screens/barcode_scan_screen.dart';
import 'package:smart_grocery/features/add_item/ui/screens/food_recognition_screen.dart';
import 'package:smart_grocery/features/dashboard/ui/screens/dashboard_screen.dart';

// Router used for app navigation
final router = GoRouter(
  initialLocation:
    '/', // Entry point route (Dashboard is root)
    
  routes: [
    // Route for Home Dashboard Screen
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const DashboardScreen();
      },
    ),

    // Route for Inventory Screen
    GoRoute(
      path: '/inventory',
      builder: (context, state) {
        return const InventoryScreen();
      },
    ),
    
    // Route for Add item screen
    GoRoute(
      path: '/add-item',
      builder: (context, state) {
        return const AddItemScreen();
      },
    ),

    // Route for Manually Add Item Screen
    GoRoute(
      path: '/manual-add-item',
      builder: (context, state) {
        return const ManuallyAddItemScreen();
      },
    ),

    // Route for Barcode Add Item Screen
    GoRoute(
      path: '/barcode-scan-add-item',
      builder: (context, state) {
        return const BarcodeScanScreen();
      },
    ),

    // Route for AI Model Add Item Screen
    GoRoute(
      path: '/ai-add-item',
      builder: (context, state) {
        return const FoodRecognitionScreen();
      },
    ),

    // Route for Edit Screen
    GoRoute(
      path: '/edit-item',
      builder: (context, state) {
        final item =
            state.extra as InventoryItem;
        return EditItemScreen(
          item: item,
        );
      },
    ),
  ],
);
