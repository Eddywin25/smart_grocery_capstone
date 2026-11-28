import 'package:flutter/material.dart';

// Card used for displaying food storage location overview
//    on grocery dashboard.
class StoredByLocationCard extends StatelessWidget {

  final int fridgeCount;
  final int fridgeExpiringSoon;
  final int freezerCount;
  final int freezerExpiringSoon;
  final int pantryCount;
  final int pantryExpiringSoon;
  final int counterCount;
  final int counterExpiringSoon;

  const StoredByLocationCard({
    super.key,

    required this.fridgeCount,
    required this.fridgeExpiringSoon,
    required this.freezerCount,
    required this.freezerExpiringSoon,
    required this.pantryCount,
    required this.pantryExpiringSoon,
    required this.counterCount,
    required this.counterExpiringSoon,
  });

  @override
  Widget build(BuildContext context) {

    return ConstrainedBox(

      constraints: const BoxConstraints(
        minWidth: 400,
        maxWidth: 400,
      ),

      child: Container(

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
          padding:
              const EdgeInsets.all(12),

          child: Column(

            children: [

              // Table Title
              const Text(
                'Stored By Location',

                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              // Space
              const SizedBox(height: 12),

              // Table Headers
              const Row(
                children: [

                  Expanded(
                    flex: 2,
                    child: SizedBox(),
                  ),

                  Expanded(
                    child: Text(
                      'Fridge',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      'Freezer',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      'Pantry',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      'Counter',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),
                ],
              ),

              const Divider(),

              // Row displaying number of food items per location
              Row(
                children: [

                  const Expanded(
                    flex: 2,

                    child: Text(
                      'Food Items',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$fridgeCount',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$freezerCount',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$pantryCount',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$counterCount',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),
                ],
              ),

              // Space
              const SizedBox(height: 8),

              // Row displaying number of food items approaching expiry per location
              Row(
                children: [

                  const Expanded(
                    flex: 2,

                    child: Text(
                      'Expiring Soon',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$fridgeExpiringSoon',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$freezerExpiringSoon',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$pantryExpiringSoon',
                      textAlign:
                          TextAlign.center,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      '$counterExpiringSoon',
                      textAlign:
                          TextAlign.center,
                    ),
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