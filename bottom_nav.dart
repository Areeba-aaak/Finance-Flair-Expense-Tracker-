import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final String currentPage;
  final Function(String) onNavigate;
  final VoidCallback onLogout;

  const BottomNav({super.key,
    required this.currentPage,
    required this.onNavigate,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    const newBackgroundGrey = Color(0xFFc8c8c8);

    return Container(
      decoration: BoxDecoration(
        color: newBackgroundGrey,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              spreadRadius: 1)
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // === THE 'page' ARGUMENT IS THE KEY ===
              // Each item now passes its unique page key to the build function.
              _buildNavItem(context, Icons.dashboard, 'Dashboard', 'dashboard'),
              _buildNavItem(context, Icons.receipt_long, 'Expenses', 'view_expense'),
              _buildNavItem(context, Icons.pie_chart, 'Reports', 'reports'), // <--- Correctly passes 'reports'
              _buildNavItem(context, Icons.category, 'Categories', 'categories'),
              _buildNavItem(context, Icons.logout, 'Logout', 'logout'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, IconData icon, String label, String page) {
    const newActiveBlue = Color(0xFF032757);
    const inactiveColor = Color(0xFF555555);

    // This logic correctly checks which page is active.
    bool isActive = currentPage == page;

    // Special case: Highlight "Expenses" even when on the detail screen
    if (page == 'view_expense' && (currentPage == 'expense_detail')) {
      isActive = true;
    }

    return Expanded(
      child: GestureDetector(
        // === THIS IS THE FIX ===
        // The onTap now uses the 'page' variable passed into the function.
        // When you tap the "Reports" icon, 'page' will be 'reports',
        // and it will correctly call onNavigate('reports').
        onTap: () {
          if (page == 'logout') {
            showDialog(
              context: context,
              builder: (BuildContext ctx) => AlertDialog(
                title: const Text('Logout'),
                content: const Text('Are you sure you want to logout?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onLogout();
                    },
                    child: const Text('Logout', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          } else {
            // This now works for ALL icons, including "Reports".
            onNavigate(page);
          }
        },
        // =======================
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? newActiveBlue : inactiveColor, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                  fontSize: 12,
                  color: isActive ? newActiveBlue : inactiveColor,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
