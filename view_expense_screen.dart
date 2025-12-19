import 'package:flutter/material.dart';
import 'models/expense.dart'; // NEW

class ViewExpensesScreen extends StatelessWidget {
  final List<Expense> expenses;
  final VoidCallback onBack;
  final Function(String) onExpenseClick;  const ViewExpensesScreen({
    super.key,
    required this.expenses,
    required this.onBack,
    required this.onExpenseClick,
  });

  @override
  Widget build(BuildContext context) {
    // --- COLOR DEFINITIONS ---
    // Although the theme sets these, it's good practice for local overrides.
    const newButtonBlue = Color(0xFF032757);

    // Sort expenses by date, newest first
    final sortedExpenses = List<Expense>.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      key: const ValueKey('view_expenses'),
      appBar: AppBar(
        title: const Text('All Expenses'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
      ),
      // The background color is handled by the global theme in main.dart
      body: sortedExpenses.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_rounded, // A more descriptive icon
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'No expenses yet',
              style: TextStyle(fontSize: 20, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              'Start tracking by adding your first expense',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 8), // Add padding to the top of the list
        itemCount: sortedExpenses.length,
        itemBuilder: (context, index) {
          final expense = sortedExpenses[index];
          return Card(
            // The margin is now controlled by the global CardTheme in main.dart
            // margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              // === THIS IS THE COLOR FIX ===
              // Updated the icon and text colors to the new theme color
              leading: const Icon(Icons.receipt_long, color: newButtonBlue),
              // ==============================
              title: Text(expense.title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '${expense.category} • ${expense.date.day}/${expense.date.month}/${expense.date.year}',
                  style: const TextStyle(fontSize: 12)),
              trailing: Text('Rs ${expense.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: newButtonBlue)), // Updated color
              onTap: () => onExpenseClick(expense.id),
            ),
          );
        },
      ),
    );
  }
}
