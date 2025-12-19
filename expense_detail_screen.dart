import 'package:flutter/material.dart';
import 'models/expense.dart'; // NEW

class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;
  final VoidCallback onBack;
  final Function(String) onEdit;
  final Function(String) onDelete;

  const ExpenseDetailScreen({
    super.key,
    required this.expense,
    required this.onBack,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // --- COLOR DEFINITIONS ---
    const newButtonBlue = Color(0xFF032757);
    const newBackgroundGrey = Color(0xFFc8c8c8);

    return Scaffold(
      key: ValueKey('expense_detail_${expense.id}'),
      // 1. UPDATED APPBAR AND BACKGROUND COLORS
      appBar: AppBar(
        backgroundColor: newButtonBlue,
        title: const Text('Expense Details'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
      ),
      backgroundColor: newBackgroundGrey,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // 2. UPDATED ICON AND TEXT COLORS
                    const Icon(Icons.receipt_long, size: 40, color: newButtonBlue),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Text(expense.title,
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: newButtonBlue))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow(
                        'Amount', 'Rs ${expense.amount.toStringAsFixed(2)}', Icons.attach_money, newButtonBlue),
                    _buildDetailRow(
                        'Category', expense.category, Icons.category, newButtonBlue),
                    _buildDetailRow(
                        'Date',
                        '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                        Icons.calendar_today, newButtonBlue),
                    if (expense.notes != null && expense.notes!.isNotEmpty)
                      _buildDetailRow(
                          'Notes', expense.notes!, Icons.notes, newButtonBlue),
                  ],
                ),
              ),
            ),
            const Spacer(), // Pushes buttons to the bottom
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => onEdit(expense.id),
                    // 3. UPDATED EDIT BUTTON COLOR
                    style: ElevatedButton.styleFrom(
                      backgroundColor: newButtonBlue,
                    ),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showDeleteDialog(context),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense permanently?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete(expense.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2. UPDATED ICON COLOR
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 16),
          Expanded(
              flex: 2,
              child: Text(label,
                  style:
                  TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800]))),
          Expanded(
              flex: 3,
              child: Text(value, style: const TextStyle(fontSize: 16, color: Color(0xFF333333)))),
        ],
      ),
    );
  }
}
