import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_grocery/features/inventory/ui/providers/inventory_provider.dart';
import 'package:smart_grocery/features/inventory/ui/widgets/inventory_item_form.dart';


// Screen for Manually Entering Information to Add Grocery Item to Inventory
class ManuallyAddItemScreen
    extends ConsumerWidget {

  const ManuallyAddItemScreen({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manual Entry',
        ),
      ),

      body: InventoryItemForm(

        saveButtonName: 'Save Item',

        // Save the item and go to inventory screen
        onSave: (item) {

          ref
            .read(
              inventoryProvider.notifier,
            )
            .addItem(item);

          context.go('/inventory');
        },
      ),
    );
  }
}

