import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_grocery/features/inventory/ui/providers/inventory_provider.dart';
import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';
import 'package:smart_grocery/features/inventory/ui/widgets/inventory_item_form.dart';

// Edit Item Screen for editing grocery inventory item
class EditItemScreen
    extends ConsumerWidget {

  final InventoryItem item;

  const EditItemScreen({
    super.key,
    required this.item,
  });

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Inventory Item',
        ),
      ),

      body: InventoryItemForm(
        // Start with existing item details
        initialItem: item,

        saveButtonName: 'Save Changes',

        // Update the item and return to previous screen
        onSave: (updatedItem) {

          ref
              .read(
                inventoryProvider.notifier,
              )
              .updateItem(updatedItem);

          context.pop();
        },
      ),
    );
  }
}