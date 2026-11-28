import 'package:flutter/material.dart';

// Card used for displaying food item rankings for Food Insights
//    on grocery dashboard.
class FoodInsightCard extends StatelessWidget {

  final String title;
  final String emptyMessage;
  final List<MapEntry<String, int>> items;
  final int numDisplayedRankedItems;

  const FoodInsightCard({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.items,
    this.numDisplayedRankedItems = 3,
  });

  @override
  Widget build(BuildContext context) {

    return ConstrainedBox(

      constraints: const BoxConstraints(
        minWidth: 400,
        maxWidth: 400,
      ),

      child:  Container(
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

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // Centered Title
              Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),


              // Space
              const SizedBox(height: 12),

              // Show empty message when no data available
              if (items.isEmpty)
                Padding(
                  padding:
                      const EdgeInsets.all(12),
                  child: 
                    Center(
                      child: 
                        Text(
                          emptyMessage,
                          textAlign: TextAlign.center,
                        ),
                    ),
                )

              // Display food insights stats
              else
                Column(
                  children: [

                    // Subheader for Food Item and associated Count
                    const Row(
                      children: [

                        Expanded(
                          child: Text(
                            'Food Item',
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        Text(
                          'Count',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const Divider(),

                    // Display specified number of ranked items
                    ...items
                        .take(numDisplayedRankedItems)
                        .toList()
                        .asMap()
                        .entries
                        .map(
                          (rankedFood) {

                            final rank = rankedFood.key + 1;  // Rank associated with index of sorted items

                            final food = rankedFood.value;  // Map entry of ranked food item

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 4,
                              ),

                              // Populate row with food ranking data
                              child: Row(
                                children: [

                                  Expanded(
                                    child: Text(
                                      '$rank. ${food.key}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),

                                  Text(
                                    '${food.value}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}