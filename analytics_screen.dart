import 'package:flutter/material.dart';
import 'models/transaction.dart';

class AnalyticsScreen extends StatelessWidget {
  final double totalIncome;
  final double totalExpenses;
  final double balance;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double monthlyBalance;
  final VoidCallback onBack;
  final VoidCallback onViewReports;

  const AnalyticsScreen({
    super.key,
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.monthlyBalance,
    required this.onBack,
    required this.onViewReports,
  });

  // Helper method to format amounts compactly
  String _formatAmountCompact(double amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}B';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    const newButtonBlue = Color(0xFF032757);
    final now = DateTime.now();
    final monthName = _getMonthName(now.month);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Monthly Statistics Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Monthly Statistics',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: newButtonBlue,
                          ),
                        ),
                        Chip(
                          label: Text(monthName),
                          backgroundColor: newButtonBlue.withOpacity(0.1),
                          labelStyle: TextStyle(color: newButtonBlue),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Income Card
                    _buildStatCard(
                      context: context,
                      title: 'Income',
                      amount: monthlyIncome,
                      icon: Icons.arrow_upward,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),

                    // Expenses Card
                    _buildStatCard(
                      context: context,
                      title: 'Expenses',
                      amount: monthlyExpenses,
                      icon: Icons.arrow_downward,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),

                    // Balance Card
                    _buildStatCard(
                      context: context,
                      title: 'Balance',
                      amount: monthlyBalance,
                      icon: Icons.account_balance_wallet,
                      color: monthlyBalance >= 0 ? Colors.blue : Colors.orange,
                    ),

                    // Visual indicator (Progress bars)
                    const SizedBox(height: 24),
                    _buildProgressBars(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Monthly Budget Card (from your screenshot)
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Budget',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Remaining Budget
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Remaining:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Rs ${_formatAmountCompact(0 - monthlyExpenses)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: monthlyExpenses > 0 ? Colors.red : Colors.green,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Budget (You can make this configurable later)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Budget:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Rs 0.00', // This can be made configurable
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Expenses
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Expenses:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Rs ${_formatAmountCompact(monthlyExpenses)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Quick Stats - FIXED OVERFLOW HERE
            Row(
              children: [
                Expanded(
                  child: _buildQuickStatCard(
                    title: 'Total Income',
                    value: totalIncome,
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickStatCard(
                    title: 'Total Expenses',
                    value: totalExpenses,
                    icon: Icons.trending_down,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Reports Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onViewReports,
                icon: const Icon(Icons.bar_chart),
                label: const Text('View Detailed Reports'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'Rs ${_formatAmountCompact(amount)}', // FIXED: Use compact format
                    style: TextStyle(
                      fontSize: 18, // Reduced from 20
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBars() {
    final total = monthlyIncome + monthlyExpenses;
    final incomePercent = total > 0 ? (monthlyIncome / total * 100) : 0;
    final expensePercent = total > 0 ? (monthlyExpenses / total * 100) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Income vs Expenses',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: incomePercent.round(),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: expensePercent.round(),
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${incomePercent.toStringAsFixed(0)}% Income',
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
            Text(
              '${expensePercent.toStringAsFixed(0)}% Expenses',
              style: const TextStyle(fontSize: 12, color: Colors.red),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickStatCard({
    required String title,
    required double value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                Expanded(
                  child: Text(
                    'Rs ${_formatAmountCompact(value)}', // FIXED: Use compact format
                    style: TextStyle(
                      fontSize: 14, // Reduced from 16
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1: return 'Jan';
      case 2: return 'Feb';
      case 3: return 'Mar';
      case 4: return 'Apr';
      case 5: return 'May';
      case 6: return 'Jun';
      case 7: return 'Jul';
      case 8: return 'Aug';
      case 9: return 'Sep';
      case 10: return 'Oct';
      case 11: return 'Nov';
      case 12: return 'Dec';
      default: return 'Month';
    }
  }
}