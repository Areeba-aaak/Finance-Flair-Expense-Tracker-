import 'package:flutter/material.dart';

class AddIncomeScreen extends StatefulWidget {
  final VoidCallback onCancel;
  final void Function(String category, double amount) onIncomeAdded;

  const AddIncomeScreen({
    super.key,
    required this.onCancel,
    required this.onIncomeAdded,
  });

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();
  String? _selectedCategory;
  List<String> _customIncomeCategories = [];

  final List<String> _defaultIncomeCategories = [
    'Salary',
    'Investments',
    'Part-Time',
    'Bonus',
    'Freelance',
    'Gifts',
    'Other Income'
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with a default category
    _selectedCategory = _defaultIncomeCategories[0];
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF032757); // Your app's primary color

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: themeColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onCancel,
        ),
        title: const Text('Add Income', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Income Sources Section
            const Text(
              'Income Sources',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Default Income Categories
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _defaultIncomeCategories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  selectedColor: themeColor,
                  labelStyle: TextStyle(
                    color: _selectedCategory == category ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),

            // Custom Income Categories
            if (_customIncomeCategories.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Custom Sources',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _customIncomeCategories.map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: themeColor,
                    labelStyle: TextStyle(
                      color: _selectedCategory == category ? Colors.white : Colors.black,
                    ),
                  );
                }).toList(),
              ),
            ],

            // Add Custom Category Button
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: Icon(Icons.add, color: themeColor),
              label: Text('Add Custom Income Source', style: TextStyle(color: themeColor)),
              onPressed: _showAddCustomCategoryDialog,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: themeColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),

            // Amount Input Section
            const SizedBox(height: 32),
            const Text(
              'Amount',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money, color: themeColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            // Selected Category Display
            const SizedBox(height: 20),
            if (_selectedCategory != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: themeColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.category, color: themeColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Selected: $_selectedCategory',
                        style: TextStyle(fontWeight: FontWeight.bold, color: themeColor),
                      ),
                    ),
                  ],
                ),
              ),

            // Save Button
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveIncome,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Add Income',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _saveIncome() {
    if (_selectedCategory == null) {
      _showErrorDialog('Please select an income source');
      return;
    }

    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      _showErrorDialog('Please enter an amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showErrorDialog('Please enter a valid amount greater than 0');
      return;
    }

    // Pass to main.dart callback - THIS SHOULD CREATE A TRANSACTION WITH type: 'income'
    widget.onIncomeAdded(_selectedCategory!, amount);

    // Clear form
    setState(() {
      _amountController.clear();
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Income added: Rs $amount from $_selectedCategory'),
        backgroundColor: const Color(0xFF032757),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAddCustomCategoryDialog() {
    _customCategoryController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Custom Income Source'),
        content: TextField(
          controller: _customCategoryController,
          decoration: const InputDecoration(
            hintText: 'Enter source name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = _customCategoryController.text.trim();
              if (name.isEmpty) {
                _showErrorDialog('Please enter a source name');
                return;
              }

              // Check if already exists
              if (_defaultIncomeCategories.contains(name) || _customIncomeCategories.contains(name)) {
                _showErrorDialog('This source already exists');
                return;
              }

              setState(() {
                _customIncomeCategories.add(name);
                _selectedCategory = name;
              });

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added new income source: $name'),
                  backgroundColor: const Color(0xFF032757),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF032757)),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}