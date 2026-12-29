import 'package:material_ui/material_ui.dart';

import '../../core/services/session_service.dart';
import '../dashboard/dashboard_screen.dart';
import '../sales/sales_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final Map<String, dynamic> sessionData;
  final SessionService sessionService;

  const MainNavigationScreen({
    super.key,
    required this.sessionData,
    required this.sessionService,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    DashboardScreen(
      sessionData: widget.sessionData,
      sessionService: widget.sessionService,
    ),
    SalesScreen(
      sessionData: widget.sessionData,
    ),
    const _ComingSoonScreen(
      title: 'Inventory',
      icon: Icons.inventory_2_outlined,
    ),
    const _ComingSoonScreen(
      title: 'More',
      icon: Icons.grid_view_rounded,
    ),
  ];

  Widget _navigationItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: SizedBox(
          height: 65,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? const Color(0xFFB8924B)
                    : const Color(0xFF888888),
                size: 23,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFFB8924B)
                      : const Color(0xFF888888),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _pages,
              ),
            ),

            Container(
              height: 65,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFECE9E2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  _navigationItem(
                    index: 0,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                  ),
                  _navigationItem(
                    index: 1,
                    icon: Icons.shopping_bag_outlined,
                    activeIcon: Icons.shopping_bag,
                    label: 'Sales',
                  ),
                  _navigationItem(
                    index: 2,
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2,
                    label: 'Inventory',
                  ),
                  _navigationItem(
                    index: 3,
                    icon: Icons.grid_view_outlined,
                    activeIcon: Icons.grid_view_rounded,
                    label: 'More',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComingSoonScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const _ComingSoonScreen({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 55,
              color: const Color(0xFFB8924B),
            ),
            const SizedBox(height: 16),
            Text(
              '$title module',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Coming soon',
              style: TextStyle(
                color: Color(0xFF888888),
              ),
            ),
          ],
        ),
      ),
    );
  }
}