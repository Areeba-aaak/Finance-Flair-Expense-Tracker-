import 'package:flutter/material.dart';
import 'models/expense.dart'; // NEW

class CategoriesScreen extends StatefulWidget {
  final List<String> categories;
  final List<Expense> expenses;
  final VoidCallback onBack;
  final Function(String) onAddCategory;

  const CategoriesScreen({
    super.key,
    required this.categories,
    required this.expenses,
    required this.onBack,
    required this.onAddCategory,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _categoryController = TextEditingController();

  Map<String, double> get categoryTotals {
    Map<String, double> totals = {for (var c in widget.categories) c: 0.0};
    for (var expense in widget.expenses) {
      if (totals.containsKey(expense.category)) {
        totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
      }
    }
    return totals;
  }

  void _addCategory() {
    final categoryName = _categoryController.text.trim();
    if (categoryName.isNotEmpty) {
      widget.onAddCategory(categoryName);
      _categoryController.clear();
      FocusScope.of(context).unfocus(); // Dismiss keyboard
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category added successfully'),
          backgroundColor: Color(0xFF032757),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- COLOR DEFINITIONS ---
    const newButtonBlue = Color(0xFF032757);
    const newBackgroundGrey = Color(0xFFc8c8c8);

    return Scaffold(
      key: const ValueKey('categories'),
      // 1. UPDATED BACKGROUND COLOR
      backgroundColor: newBackgroundGrey,
      appBar: AppBar(
        title: const Text('Categories'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add New Category',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        // 2. UPDATED TEXT COLOR
                        color: newButtonBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _categoryController,
                            decoration: const InputDecoration(
                              labelText: 'Category Name',
                              border: OutlineInputBorder(),
                              // 2. UPDATED ICON COLOR
                              prefixIcon: Icon(Icons.add, color: newButtonBlue),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _addCategory,
                          style: ElevatedButton.styleFrom(
                            // 3. UPDATED BUTTON COLOR
                            backgroundColor: newButtonBlue,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'All Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          // 2. UPDATED TEXT COLOR
                          color: newButtonBlue,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: widget.categories.isEmpty
                            ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.category, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No categories yet',
                                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                            : ListView.builder(
                          itemCount: widget.categories.length,
                          itemBuilder: (context, index) {
                            final category = widget.categories[index];
                            final total = categoryTotals[category] ?? 0;
                            final expenseCount = widget.expenses.where((e) => e.category == category).length;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              // Make list items slightly lighter than background
                              color: Colors.white.withOpacity(0.7),
                              elevation: 0,
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    // 2. UPDATED ICON BACKGROUND
                                    color: newButtonBlue.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  // 2. UPDATED ICON COLOR
                                  child: const Icon(Icons.category, color: newButtonBlue),
                                ),
                                title: Text(
                                  category,
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                                ),
                                subtitle: Text('$expenseCount expense${expenseCount == 1 ? '' : 's'}'),
                                trailing: Text(
                                  'Rs ${total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    // 2. UPDATED TEXT COLOR
                                    color: newButtonBlue,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
