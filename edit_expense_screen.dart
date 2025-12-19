import 'package:flutter/material.dart';
import 'models/expense.dart'; // NEW

class EditExpenseScreen extends StatefulWidget {
  final Expense expense;
  final Function(String, Expense) onSave;
  final VoidCallback onCancel;
  final List<String> categories;

  const EditExpenseScreen({
    super.key,
    required this.expense,
    required this.onSave,
    required this.onCancel,
    required this.categories,
  });

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.expense.title;
    _amountController.text = widget.expense.amount.toString();
    _selectedCategory = widget.categories.contains(widget.expense.category)
        ? widget.expense.category
        : (widget.categories.isNotEmpty ? widget.categories.first : null);
    _selectedDate = widget.expense.date;
    _notesController.text = widget.expense.notes ?? '';
  }

  void _saveExpense() {
    final title = _titleController.text.trim();
    // Clean the input before parsing for robustness
    final amount = double.tryParse(_amountController.text.trim().replaceAll(',', ''));

    if (title.isEmpty || amount == null || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill all required fields'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final updatedExpense = Expense(
      id: widget.expense.id,
      title: title,
      amount: amount,
      category: _selectedCategory!,
      date: _selectedDate,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    widget.onSave(widget.expense.id, updatedExpense);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- COLOR DEFINITIONS ---
    const newButtonBlue = Color(0xFF032757);
    const newBackgroundGrey = Color(0xFFc8c8c8);

    return Scaffold(
      key: ValueKey('edit_expense_${widget.expense.id}'),
      // 1. UPDATED APPBAR COLOR
      appBar: AppBar(
        backgroundColor: newButtonBlue,
        title: const Text('Edit Expense'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onCancel),
      ),
      // 2. UPDATED BACKGROUND COLOR
      backgroundColor: newBackgroundGrey,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Using TextFormField for better validation integration if needed later
            TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Expense Title *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    // 3. UPDATED ICON COLOR
                    prefixIcon: Icon(Icons.title, color: newButtonBlue))),
            const SizedBox(height: 16),
            TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                    labelText: 'Amount *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    // 3. UPDATED ICON COLOR
                    prefixIcon: Icon(Icons.attach_money, color: newButtonBlue)),
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            if (widget.categories.isNotEmpty)
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    // 3. UPDATED ICON COLOR
                    prefixIcon: Icon(Icons.category, color: newButtonBlue)),
                items: widget.categories.map((c) => DropdownMenuItem<String>(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
              ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    // 3. UPDATED ICON COLOR
                    prefixIcon: Icon(Icons.calendar_today, color: newButtonBlue)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                    // 3. UPDATED ICON COLOR
                    const Icon(Icons.arrow_drop_down, color: newButtonBlue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    // 3. UPDATED ICON COLOR
                    prefixIcon: Icon(Icons.notes, color: newButtonBlue)),
                maxLines: 3),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: widget.onCancel,
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Color(0xFF555555))),
                        child: const Text('Cancel', style: TextStyle(color: Color(0xFF333333))))),
                const SizedBox(width: 12),
                Expanded(
                    child: ElevatedButton(
                        onPressed: _saveExpense,
                        // 4. UPDATED BUTTON COLOR
                        style: ElevatedButton.styleFrom(
                            backgroundColor: newButtonBlue, padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: const Text('Update Expense', style: TextStyle(fontSize: 16)))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
