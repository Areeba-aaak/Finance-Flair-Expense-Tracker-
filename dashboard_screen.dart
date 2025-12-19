import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'models/expense.dart';
import 'dart:math';
import 'services/hive_services.dart';
import 'models/transaction.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;
  final List<Expense> expenses;
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onViewExpenses;
  final Function(String) onExpenseClick;
  final VoidCallback onCategories;
  final VoidCallback onLogout;
  final Function(String) onNavigate;
  final VoidCallback? onDebugCheck;
  final VoidCallback? onDebugTest;

  const DashboardScreen({
    super.key,
    required this.userName,
    required this.expenses,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onViewExpenses,
    required this.onExpenseClick,
    required this.onCategories,
    required this.onLogout,
    required this.onNavigate,
    this.onDebugCheck,
    this.onDebugTest,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Get transactions from Hive to check type field
  List<Transaction> get _transactions {
    try {
      return HiveService().getAllTransactions();
    } catch (e) {
      print("Error getting transactions: $e");
      return [];
    }
  }

  // CORRECTED: Calculate total expenses using Transaction.type field
  double get totalExpenses {
    return _transactions
        .where((t) => t.type.toLowerCase() == 'expense')
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // CORRECTED: Calculate total income using Transaction.type field
  double get totalIncome {
    return _transactions
        .where((t) => t.type.toLowerCase() == 'income')
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  double get balance => totalIncome - totalExpenses;

  // CHANGED: Weekly to Monthly - Get last 30 days of EXPENSE data only
  List<FlSpot> get monthlySpots {
    final today = DateTime.now();
    List<double> dailyTotals = List.generate(30, (_) => 0.0);

    for (var transaction in _transactions) {
      // Only include EXPENSES, not income
      if (transaction.type.toLowerCase() == 'expense') {
        final difference = today.difference(transaction.date).inDays;
        if (difference >= 0 && difference < 30) {
          dailyTotals[29 - difference] += transaction.amount;
        }
      }
    }
    return List.generate(30, (index) => FlSpot(index.toDouble(), dailyTotals[index])).toList();
  }

  // NEW: Get current month's total EXPENSES only
  double get monthlyTotal {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    return _transactions
        .where((transaction) =>
    transaction.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
        transaction.date.isBefore(lastDayOfMonth.add(const Duration(days: 1))) &&
        transaction.type.toLowerCase() == 'expense')
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // SUPER COMPACT format for very large amounts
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

  // Helper method for category icons
  Icon _getCategoryIcon(String category, String type) {
    final themeColor = const Color(0xFF032757);

    if (type.toLowerCase() == 'income') {
      return Icon(Icons.attach_money, color: themeColor);
    }

    switch (category.toLowerCase()) {
      case 'food & dining':
        return Icon(Icons.restaurant, color: themeColor);
      case 'shopping':
        return Icon(Icons.shopping_cart, color: themeColor);
      case 'transportation':
        return Icon(Icons.directions_car, color: themeColor);
      case 'entertainment':
        return Icon(Icons.movie, color: themeColor);
      case 'bills & utilities':
        return Icon(Icons.receipt, color: themeColor);
      case 'healthcare':
        return Icon(Icons.medical_services, color: themeColor);
      case 'travel':
        return Icon(Icons.flight, color: themeColor);
      default:
        return Icon(Icons.money_off, color: themeColor);
    }
  }

  // Get recent transactions (mixed income and expenses)
  List<Transaction> get recentTransactions {
    final transactions = _transactions;
    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions.length > 3 ? transactions.take(3).toList() : transactions;
  }

  // Helper method to show delete confirmation dialog
  void _showDeleteDialog(BuildContext context, Transaction transaction) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Delete Transaction"),
          content: Text("Delete '${transaction.category}' - Rs ${transaction.amount.toStringAsFixed(2)}?"),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                HiveService().deleteTransaction(transaction.id);
                Navigator.of(context).pop();
                setState(() {}); // Refresh UI

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("'${transaction.category}' deleted"),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recentTransactionsList = recentTransactions;
    final double maxSpotY = monthlySpots.isEmpty ? 100 : monthlySpots.map((spot) => spot.y).reduce(max) * 1.2;
    final themeColor = const Color(0xFF032757);

    return Scaffold(
      key: const ValueKey('dashboard'),
      appBar: AppBar(
        title: Text('Welcome, ${widget.userName}!'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFinancialSummaryCard(context, themeColor),
            const SizedBox(height: 24),
            _buildActionButtons(context, themeColor),
            const SizedBox(height: 24),
            _buildMonthlyChartCard(context, maxSpotY, themeColor),
            const SizedBox(height: 24),
            _buildMonthlySummaryCard(context, themeColor),
            const SizedBox(height: 24),
            _buildRecentTransactionsSection(context, recentTransactionsList, themeColor),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onAddExpense,
        tooltip: 'Add Expense',
        backgroundColor: themeColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFinancialSummaryCard(BuildContext context, Color themeColor) {
    final hiveCount = _transactions.length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Financial Summary',
              style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Income',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Expenses',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Balance',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.black),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Rs ${_formatAmountCompact(totalIncome)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black, // Changed to black
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Rs ${_formatAmountCompact(totalExpenses)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black, // CHANGED: Red to black
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Rs ${_formatAmountCompact(balance)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black, // Changed to black
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: Colors.grey[300]),
            const SizedBox(height: 8),
            Text(
              'Hive: $hiveCount transactions',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Color themeColor) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.5,
      children: [
        _buildActionButton(
          context: context,
          icon: Icons.list_alt,
          label: 'View All',
          onTap: widget.onViewExpenses,
          themeColor: themeColor,
        ),
        _buildActionButton(
          context: context,
          icon: Icons.category,
          label: 'Categories',
          onTap: widget.onCategories,
          themeColor: themeColor,
        ),
        _buildActionButton(
          context: context,
          icon: Icons.analytics,
          label: 'Analytics',
          onTap: () => widget.onNavigate('analytics'),
          themeColor: themeColor,
        ),
        _buildActionButton(
          context: context,
          icon: Icons.bar_chart,
          label: 'Reports',
          onTap: () => widget.onNavigate('reports'),
          themeColor: themeColor,
        ),
        _buildActionButton(
          context: context,
          icon: Icons.attach_money,
          label: 'Add Income',
          onTap: widget.onAddIncome,
          themeColor: themeColor, // Changed from green to theme color
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color themeColor,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMonthlyChartCard(BuildContext context, double maxSpotY, Color themeColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Monthly Spending (Last 30 Days)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: monthlySpots.isEmpty
                  ? const Center(child: Text("No data for this month"))
                  : LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: monthlySpots,
                      isCurved: true,
                      color: themeColor,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: themeColor.withOpacity(0.2)),
                    ),
                  ],
                  minX: 0,
                  maxX: 29,
                  minY: 0,
                  maxY: maxSpotY > 0 ? maxSpotY : 100,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlySummaryCard(BuildContext context, Color themeColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This Month\'s Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monthly Expenses', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    Text('Rs ${monthlyTotal.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: themeColor)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Average', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    Text('Rs ${monthlyTotal > 0 ? (monthlyTotal / DateTime.now().day).toStringAsFixed(2) : "0.00"}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: monthlyTotal > 0 ? (monthlyTotal / 100000).clamp(0.0, 1.0) : 0,
              backgroundColor: Colors.grey[200],
              color: themeColor,
            ),
            const SizedBox(height: 4),
            Text('${(monthlyTotal / 100000 * 100).toStringAsFixed(1)}% of monthly budget',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactionsSection(BuildContext context, List<Transaction> recentTransactions, Color themeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        recentTransactions.isEmpty
            ? const Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Center(
              child: Text(
                'No transactions logged yet.\nTap the + button to add one!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        )
            : ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentTransactions.length,
          itemBuilder: (context, index) {
            final transaction = recentTransactions[index];
            final isIncome = transaction.type.toLowerCase() == 'income';

            return Card(
              child: ListTile(
                leading: _getCategoryIcon(transaction.category, transaction.type),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.category,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isIncome ? themeColor.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isIncome ? 'Income' : 'Expense',
                        style: TextStyle(
                          fontSize: 10,
                          color: isIncome ? themeColor : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Rs ${_formatAmountCompact(transaction.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isIncome ? themeColor : Colors.red,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 22,
                      ),
                      onPressed: () {
                        _showDeleteDialog(context, transaction);
                      },
                    ),
                  ],
                ),
                onTap: () => widget.onExpenseClick(transaction.id),
              ),
            );
          },
        ),
      ],
    );
  }
}