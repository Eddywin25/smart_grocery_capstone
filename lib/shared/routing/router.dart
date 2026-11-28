
import 'package:go_router/go_router.dart';
import '../../features/inventory/domain/models/inventory_item.dart';
import '../../features/inventory/ui/screens/edit_item_screen.dart';
import '../../features/inventory/ui/screens/inventory_screen.dart';
import '../../features/add_item/ui/screens/add_item_screen.dart';
import '../../features/add_item/ui/screens/manually_add_item_screen.dart';
import '../../features/add_item/ui/screens/barcode_scan_screen.dart';
import '../../features/add_item/ui/screens/food_recognition_screen.dart';
import 'package:smart_grocery/features/dashboard/ui/screens/dashboard_screen.dart';

// Router used for app navigation
final router = GoRouter(
  initialLocation:
    '/', // Entry point route
    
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
    
    GoRoute(
      path: '/add-item',
      builder: (context, state) {
        return const AddItemScreen();
      },
    ),

    GoRoute(
      path: '/manual-add-item',
      builder: (context, state) {
        return const ManuallyAddItemScreen();
      },
    ),

    GoRoute(
      path: '/barcode-scan-add-item',
      builder: (context, state) {
        return const BarcodeScanScreen();
      },
    ),

    GoRoute(
      path: '/ai-add-item',
      builder: (context, state) {
        return const FoodRecognitionScreen();
      },
    ),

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

    GoRoute(
    path: '/dashboard',
    builder: (context, state) {
        return const DashboardScreen();
      },
    ),

  ],
);
