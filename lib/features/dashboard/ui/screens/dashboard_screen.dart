import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_grocery/features/dashboard/ui/widgets/stored_by_location_card.dart';
import 'package:smart_grocery/features/inventory/ui/providers/inventory_provider.dart';
import 'package:smart_grocery/features/inventory/data/repos/food_history_repo.dart';
import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';
import 'package:smart_grocery/shared/utilities/string_display_utility.dart';
import 'package:smart_grocery/features/dashboard/ui/widgets/food_insights_card.dart';
import 'package:smart_grocery/shared/widgets/navigation_bar.dart';


// Dashboard screen
class DashboardScreen extends ConsumerStatefulWidget {

  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen>
    createState() =>
      _DashboardScreenState();
}

// Class used to manage dashboard screen state
class _DashboardScreenState
  extends ConsumerState<DashboardScreen> {

  static const int maxExpiringItemsShown = 3; // Sets the max number of expiring items displayed

  bool _showAllExpiringItems = false;  // Flag for displaying all expiring items

  @override
  Widget build(BuildContext context) {

  final inventory = ref.watch(inventoryProvider); // Grocery inventory

  final totalInventoryCount = inventory.length;   // Number of groceries in inventory

  // Items approaching expiry
  final expiringItems =
  inventory.where(
    (item) => item.expiresSoon,
  ).toList();

  // Sort items by soonest expiry
  expiringItems.sort((item1, item2) => item1.expiryDate.compareTo(item2.expiryDate));

  // Only show specified # of epxiring items
  final shownExpiringItems =
    _showAllExpiringItems
        ? expiringItems
        : expiringItems
            .take(maxExpiringItemsShown)
            .toList();

  // Number of groceries expiring soon
  final expiringSoonCount = expiringItems.length;


  // Percentage of groceries that aren't expiring soon
  final percentFresh =
  totalInventoryCount == 0
      ? 100
      : (((totalInventoryCount -
              expiringSoonCount) /
          totalInventoryCount) *
        100).round();

  // Load history repository
  final foodHistory =
    FoodHistoryRepository().loadHistory();

  // Set Map for consumed foods
  final Map<String, int> consumedFoods = {};

  // Traverse through food history and determine consumed/finished items
  for (final event in foodHistory) {

    if (
      event.outcome ==
      FoodItemOutcome.finished
    ) {

      consumedFoods.update(
        event.itemName,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }

  // Create a list of consumed items
  final mostConsumed = consumedFoods.entries.toList();

  // Sort the list of consumed items to determine most consumed
  mostConsumed.sort((item1, item2) => item2.value.compareTo(item1.value));



  // Set Map for spoiled foods
  final Map<String, int> spoiledFoods = {};

  // Traverse through food history and determine spoiled food items
  for (final event in foodHistory) {

    if (
      event.outcome ==
      FoodItemOutcome.spoiled
    ) {

      spoiledFoods.update(
        event.itemName,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }

  // Create a list of spoiled items
  final mostSpoiled = spoiledFoods.entries.toList();

  // Sort the list of spoiled items to determine most consumed
  mostSpoiled.sort((item1, item2) => item2.value.compareTo(item1.value));



  // Set Map for deleted/discarded food items
  final Map<String, int> discardedFoods = {};

  // Traverse through food history and determine discarded food items
  for (final event in foodHistory) {

    if (
      event.outcome ==
      FoodItemOutcome.deleted
    ) {

      discardedFoods.update(
        event.itemName,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }

  // Create a list of discarded items
  final mostDiscarded = discardedFoods.entries.toList();

  // Sort the list of discarded items to determine most consumed
  mostDiscarded.sort((item1, item2) => item2.value.compareTo(item1.value));


  final fridgeCount = inventory.where(
    (item) =>
        item.location == StorageLocation.fridge,
  ).length;

  final fridgeExpiringSoon = inventory.where(
    (item) =>
        item.location ==
            StorageLocation.fridge && item.expiresSoon,
  ).length;

  final freezerCount = inventory.where(
    (item) =>
        item.location == StorageLocation.freezer,
  ).length;

  final freezerExpiringSoon = inventory.where(
    (item) =>
        item.location ==
            StorageLocation.freezer && item.expiresSoon,
  ).length;

  final pantryCount = inventory.where(
    (item) =>
        item.location == StorageLocation.pantry,
  ).length;

  final pantryExpiringSoon = inventory.where(
    (item) =>
        item.location ==
            StorageLocation.pantry && item.expiresSoon,
  ).length;

  final counterCount = inventory.where(
    (item) =>
        item.location == StorageLocation.counter,
  ).length;

  final counterExpiringSoon = inventory.where(
    (item) =>
        item.location ==
            StorageLocation.counter && item.expiresSoon,
  ).length;

  // Display Dasbboard UI
  return Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: const Text(
        'Grocery Dashboard',
      ),
    ),

    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // Summary header
          const Text(
            'Inventory Summary',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          // Space
          const SizedBox(height: 16),

          ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 700,
          ),

          child:  
            // Inventory summary highlights and stats
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: const Color(0xFF0D6F06), // Color(0xFF254F3D),
                borderRadius: BorderRadius.circular(24),
              ),

              // Inventory Overview Information
              child: Row(
                children: [

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const Text(
                          'YOUR KITCHEN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),

                        // Space
                        const SizedBox(height: 16),

                        // Display Inventory Count
                        Text(
                          'You have $totalInventoryCount\n' 
                          '${totalInventoryCount.itemReference()} currently',
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Space
                        const SizedBox(height: 12),

                        // Display number of items close to expiry
                        Text(
                          '$expiringSoonCount ${expiringSoonCount.itemReference()}'
                          ' ${expiringSoonCount.needReference()} your attention',
                          style: TextStyle(
                            color: Colors.yellow.shade200,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Space for Percent Freshness Radial Dial
                  SizedBox(
                    width: 90,
                    height: 90,

                    child: Stack(
                      alignment: Alignment.center,

                      children: [

                        SizedBox(
                          width: 90,
                          height: 90,

                          // Radial dial for % fresh food
                          child: CircularProgressIndicator(
                            value: percentFresh / 100,
                            strokeWidth: 6,
                            backgroundColor:Colors.white24,
                            valueColor:
                                AlwaysStoppedAnimation(
                                  Colors.yellow.shade400,
                                ),
                          ),
                        ),

                        // Display freshness percentages within radial dial
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$percentFresh%',

                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const Text(
                              'fresh',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),

          // Space
          const SizedBox(height: 24),

          // Expiring Soon Row
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [

              // Header for items that will expire soon
              const Text(
                'Expiring Soon',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              // Display button to show items that are expiring soon. 
              //    Allows toggling showing all/less.
              if (expiringItems.length > maxExpiringItemsShown)
                TextButton(
                  onPressed: () {

                    setState(() {
                      _showAllExpiringItems =
                          !_showAllExpiringItems;
                    });

                  },

                  child: Text(
                    _showAllExpiringItems
                        ? 'Show Less'
                        : 'See All',
                  ),
                ),
            ],
          ),

          ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 500,
          ),

          child: 

            Container(
              width: double.infinity,

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(24),

                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 3,
                ),
              ),

              child: 
                expiringItems.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No items are expiring within $expiringSoonThresholdDays days!',
                        ),
                      ),
                    )
                  :
                  // List all items approaching expiry and days until expiry
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: shownExpiringItems.length,
                    itemBuilder: (context, index) {
                      final item = shownExpiringItems[index];

                      return ListTile(
                        title: Text(
                          item.displayItemName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        subtitle: Text(
                          '${item.displayQuantPackage} in '
                          '${item.displayItemLocation}',
                        ),

                        trailing: Text(
                          item.expiryTime,
                            style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          )
                        ),
                      );
                    },

                    separatorBuilder:
                        (context, index) =>
                            const Divider(
                              height: 1,
                            ),
                  ),
            ),
          ),

          // Space
          const SizedBox(height: 24),

          // Heading for Food Insights
          const Text(
            'Food Insights',
            style: TextStyle(
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          // Card for Most Consumed Food Rankings
          FoodInsightCard(
            title: 'Most Consumed', 
            emptyMessage: 
              'No consumption history yet.\n\n'
              'Food items will populate here\n'
              'as items are finished.',
            items: mostConsumed,
            numDisplayedRankedItems: 3,
          ),

          // Space
          const SizedBox(height: 6),

          // Card for Most Spoiled Food Rankings
          FoodInsightCard(
            title: 'Most Spoiled', 
            emptyMessage: 
              'No spoiled food history yet.\n\n'
              'Spoiled food items will populate here\n'
              'as items are marked as spoiled.',
            items: mostSpoiled,
            numDisplayedRankedItems: 3,
          ),

          // Space
          const SizedBox(height: 6),

          // Card for Most Discarded/Unused Food Rankings
          FoodInsightCard(
            title: 'Most Unused', 
            emptyMessage: 
              'No unused food history yet.\n\n'
              'Unused food items will populate here\n'
              'as items are deleted from inventory.', 
            items: mostDiscarded,
            numDisplayedRankedItems: 3,
          ),

          // Space
          const SizedBox(height: 24),

          // Stored By Location Header
          const Text(
            'Stored By Location',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Space
          const SizedBox(height: 12),

          // Tablular view of items per storage location
          StoredByLocationCard(
            fridgeCount: fridgeCount, 
            fridgeExpiringSoon: fridgeExpiringSoon, 
            freezerCount: freezerCount, 
            freezerExpiringSoon: freezerExpiringSoon, 
            pantryCount: pantryCount, 
            pantryExpiringSoon: pantryExpiringSoon, 
            counterCount: counterCount, 
            counterExpiringSoon: counterExpiringSoon,
          )

        ],
      ),
    ),

    // Navigation Bar
    bottomNavigationBar:
      const AppNavigationBar(currentIndex: 0),

  );
  }
}