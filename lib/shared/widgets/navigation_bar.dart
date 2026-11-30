import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';


// Shared navigational bar class used accross app
class AppNavigationBar extends StatelessWidget {

  final int currentIndex;

  const AppNavigationBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {

    return NavigationBar(

      selectedIndex: currentIndex,

      // Assigning routing index for each navigational app page
      onDestinationSelected: (index) {

        switch (index) {

          case 0:
            context.go('/');  // Home Dashboard screen
            break;

          case 1:
            context.go('/inventory');
            break;

          case 2:
            context.go('/add-item');
            break;
        }
      },

      destinations: const [

        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),

        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Inventory',
        ),

        NavigationDestination(
          icon: Icon(Icons.add_box_outlined),
          selectedIcon: Icon(Icons.add_box),
          label: 'Add Item',
        ),
      ],
    );
  }
}
