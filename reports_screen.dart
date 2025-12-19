import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'models/expense.dart';

class ReportsScreen extends StatelessWidget {
  final List<Expense> expenses;
  final VoidCallback onBack;

  const ReportsScreen({
    super.key,
    required this.expenses,
    required this.onBack,
  });

  // Calculates the total expense for each category
  Map<String, double> get categoryTotals {
    final Map<String, double> data = {};
    for (var expense in expenses) {
      data.update(expense.category, (value) => value + expense.amount,
          ifAbsent: () => expense.amount);
    }
    return data;
  }

  // NEW: Get monthly expenses (current month)
  Map<String, double> get monthlyCategoryTotals {
    final Map<String, double> data = {};
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    for (var expense in expenses) {
      if (expense.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(lastDayOfMonth.add(const Duration(days: 1)))) {
        data.update(expense.category, (value) => value + expense.amount,
            ifAbsent: () => expense.amount);
      }
    }
    return data;
  }

  // NEW: Get monthly total
  double get monthlyTotal {
    final monthlyTotals = monthlyCategoryTotals;
    return monthlyTotals.values.fold(0.0, (sum, value) => sum + value);
  }

  // Generates a list of colors for the pie chart slices
  List<Color> get pieChartColors {
    return [
      Colors.blue.shade400,
      Colors.red.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.pink.shade300,
      Colors.amber.shade600,
      Colors.indigo.shade400,
      Colors.cyan.shade400,
      Colors.lime.shade600,
      Colors.brown.shade400,
    ];
  }

  @override
  Widget build(BuildContext context) {
    const newButtonBlue = Color(0xFF032757);

    // CHANGED: Use monthlyCategoryTotals instead of all totals
    final totals = monthlyCategoryTotals;
    final sortedCategories = totals.keys.toList()
      ..sort((a, b) => totals[b]!.compareTo(totals[a]!));

    // Create a map to store category-color pairs for consistency
    final Map<String, Color> categoryColors = {};
    for (int i = 0; i < sortedCategories.length; i++) {
      categoryColors[sortedCategories[i]] = pieChartColors[i % pieChartColors.length];
    }

    // Generate chart sections with consistent colors
    final chartSections = sortedCategories.map((category) {
      final value = totals[category]!;
      final color = categoryColors[category]!;

      return PieChartSectionData(
        color: color,
        value: value,
        title: monthlyTotal > 0 ? '${(value / monthlyTotal * 100).toStringAsFixed(0)}%' : '0%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Expense Report'), // CHANGED: Added "Monthly"
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
      ),
      body: expenses.isEmpty || monthlyTotal == 0
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No data for report', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
            Text('Add some expenses to see a chart.', style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // NEW: Monthly Summary Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('Monthly Total', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                    Text('Rs ${monthlyTotal.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: newButtonBlue)),
                    const SizedBox(height: 8),
                    Text('${DateTime.now().month}/${DateTime.now().year}',
                        style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: chartSections,
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  startDegreeOffset: 180, // Makes the chart start at top
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Monthly Breakdown',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: newButtonBlue,
                          ),
                        ),
                        Chip(
                          label: Text('This Month'),
                          backgroundColor: newButtonBlue.withOpacity(0.1),
                          labelStyle: TextStyle(color: newButtonBlue),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: sortedCategories.length,
                    itemBuilder: (context, index) {
                      final category = sortedCategories[index];
                      final total = totals[category]!;
                      final percentage = monthlyTotal > 0 ? (total / monthlyTotal * 100) : 0;
                      final color = categoryColors[category]!;

                      return ListTile(
                        leading: Icon(
                          Icons.circle,
                          color: color,
                          size: 16,
                        ),
                        title: Text(category, style: const TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: Text('${percentage.toStringAsFixed(1)}%'),
                        trailing: Text(
                          'Rs ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: newButtonBlue,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}