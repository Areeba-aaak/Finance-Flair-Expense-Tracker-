import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import Hive service - CORRECTED FILENAME
import 'services/hive_services.dart';  // Changed from 'hive_service.dart'
import 'models/transaction.dart';

// HIVE IMPORTS
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

// SCREEN IMPORTS
import 'splash_screen.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'add_expense_screen.dart';
import 'edit_expense_screen.dart';
import 'view_expense_screen.dart';
import 'expense_detail_screen.dart';
import 'categories_screen.dart';
import 'reports_screen.dart';
import 'models/expense.dart';
import 'register_screen.dart';

// ADD THIS IMPORT FOR THE NEW INCOME SCREEN
import 'add_income_screen.dart';

// ADD IMPORT FOR ANALYTICS SCREEN
import 'analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive FIRST - WITH PROPER WEB SUPPORT
  try {
    print("🚀 Initializing Hive...");

    // Initialize Hive framework FIRST
    await Hive.initFlutter();

    // REGISTER THE TRANSACTION ADAPTER - THIS IS CRITICAL!
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionAdapter());
      print("✅ Transaction adapter registered");
    }

    // Initialize HiveService AFTER registering adapter
    final hiveService = HiveService();
    await hiveService.init();

    // DEBUG: Check existing data
    final existingTransactions = hiveService.getAllTransactions();
    print("📊 Initial transaction count: ${existingTransactions.length}");

    // REMOVE EXISTING StartupTest ENTRIES
    await hiveService.removeTestTransactions();

    print("🎉 Hive initialization complete");

  } catch (e) {
    print("❌ Hive initialization error: $e");
  }

  // Then Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("✅ Firebase initialized successfully");
  } catch (e) {
    print("❌ Firebase initialization error: $e");
  }

  runApp(const FinanceFlairApp());
}

class FinanceFlairApp extends StatelessWidget {
  const FinanceFlairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Flair',
      theme: ThemeData(
        primaryColor: const Color(0xFF032757),
        scaffoldBackgroundColor: const Color(0xFFc8c8c8),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF032757),
          secondary: Color(0xFF032757),
          background: Color(0xFFc8c8c8),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF032757),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF032757),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }

          if (snapshot.hasData) {
            // User is logged in - show main app
            return const AppNavigator();
          }

          // User is not logged in - show auth flow
          return const AuthFlowNavigator();
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthFlowNavigator extends StatefulWidget {
  const AuthFlowNavigator({super.key});

  @override
  State<AuthFlowNavigator> createState() => _AuthFlowNavigatorState();
}

class _AuthFlowNavigatorState extends State<AuthFlowNavigator> {
  String _currentScreen = 'login';

  void _navigateTo(String screen) {
    setState(() {
      _currentScreen = screen;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    switch (_currentScreen) {
      case 'login':
        screen = LoginScreen(
          onGoToRegister: () => _navigateTo('register'),
        );
        break;
      case 'register':
        screen = RegisterScreen(
          onGoToLogin: () => _navigateTo('login'),
        );
        break;
      default:
        screen = LoginScreen(
          onGoToRegister: () => _navigateTo('register'),
        );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: screen,
    );
  }
}

class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<AppNavigator> {
  String _currentScreen = 'dashboard';
  List<Transaction> _transactions = [];
  String? _selectedTransactionId;

  final List<String> _categories = [
    'Food & Dining',
    'Shopping',
    'Transportation',
    'Entertainment',
    'Bills & Utilities',
    'Healthcare',
    'Travel',
    'Other'
  ];

  // ADD INCOME CATEGORIES
  final List<String> _incomeCategories = [
    'Investments',
    'Part-Time',
    'Bonus',
    'Salary',
    'Freelance',
    'Gifts',
    'Other Income'
  ];

  // Create a single instance of HiveService
  final HiveService _hiveService = HiveService();

  @override
  void initState() {
    super.initState();
    _loadLocalTransactions();
  }

  Future<void> _loadLocalTransactions() async {
    try {
      print("🔄 Loading transactions from Hive...");

      // Make sure HiveService is initialized
      await _hiveService.init();
      final transactions = _hiveService.getAllTransactions();

      print("📥 Retrieved ${transactions.length} transactions from Hive");
      print("📦 Found ${transactions.length} transactions in Hive");

      setState(() {
        _transactions = transactions;
      });

      print("✅ Loaded ${transactions.length} transactions into UI");

    } catch (e) {
      print("❌ Error in _loadLocalTransactions: $e");
    }
  }

  void _navigateTo(String screen, {String? transactionId}) {
    setState(() {
      _currentScreen = screen;
      _selectedTransactionId = transactionId;
    });
  }

  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> _addTransaction(Transaction transaction) async {
    try {
      await _hiveService.addTransaction(transaction);

      setState(() {
        _transactions.add(transaction);
        // Sort by date (newest first)
        _transactions.sort((a, b) => b.date.compareTo(a.date));
        _currentScreen = 'dashboard';
      });

      print("✅ Transaction added successfully");

    } catch (e) {
      print("❌ Error adding transaction: $e");
    }
  }

  Future<void> _updateTransaction(String transactionId, Transaction updatedTransaction) async {
    try {
      await _hiveService.updateTransaction(updatedTransaction);

      setState(() {
        final index = _transactions.indexWhere((t) => t.id == transactionId);
        if (index != -1) {
          _transactions[index] = updatedTransaction;
        }
        _selectedTransactionId = null;
        _currentScreen = 'view_expense';
      });

      print("✅ Transaction updated successfully");

    } catch (e) {
      print("❌ Error updating transaction: $e");
    }
  }

  Future<void> _deleteTransaction(String transactionId) async {
    try {
      await _hiveService.deleteTransaction(transactionId);

      setState(() {
        _transactions.removeWhere((t) => t.id == transactionId);
        _selectedTransactionId = null;
        _currentScreen = 'view_expense';
      });

      print("✅ Transaction deleted successfully");

    } catch (e) {
      print("❌ Error deleting transaction: $e");
    }
  }

  void _addCategory(String category) {
    setState(() {
      if (!_categories.contains(category)) {
        _categories.add(category);
      }
    });
  }

  // ADD METHOD FOR INCOME CATEGORIES
  void _addIncomeCategory(String category) {
    setState(() {
      if (!_incomeCategories.contains(category)) {
        _incomeCategories.add(category);
      }
    });
  }

  Transaction? get _selectedTransaction {
    if (_selectedTransactionId == null) return null;
    try {
      return _transactions.firstWhere((t) => t.id == _selectedTransactionId);
    } catch (e) {
      return null;
    }
  }

  String get _userName {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName ?? user?.email ?? 'User';
  }

  // Convert Transaction to Expense for screens that still expect Expense objects
  Expense _transactionToExpense(Transaction transaction) {
    return Expense(
      id: transaction.id,
      title: transaction.category,
      amount: transaction.amount,
      category: transaction.category,
      date: transaction.date,
      notes: transaction.description ?? '',
    );
  }

  List<Expense> get _expensesAsExpenseObjects {
    return _transactions.map(_transactionToExpense).toList();
  }

  // NEW: Calculate total income
  double get _totalIncome {
    return _transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // NEW: Calculate total expenses
  double get _totalExpenses {
    return _transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // NEW: Calculate balance (Income - Expenses)
  double get _balance {
    return _totalIncome - _totalExpenses;
  }

  // NEW: Calculate monthly income
  double get _monthlyIncome {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    return _transactions
        .where((t) => t.type == 'income' &&
        t.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
        t.date.isBefore(lastDayOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // NEW: Calculate monthly expenses
  double get _monthlyExpenses {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    return _transactions
        .where((t) => t.type == 'expense' &&
        t.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
        t.date.isBefore(lastDayOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // NEW: Calculate monthly balance
  double get _monthlyBalance {
    return _monthlyIncome - _monthlyExpenses;
  }

  // DEBUG METHOD: Check Hive storage
  void _debugCheckHiveStorage() {
    print("\n=== HIVE STORAGE CHECK ===");
    try {
      final transactions = _hiveService.getAllTransactions();
      print("📊 Total transactions in Hive: ${transactions.length}");
      for (var i = 0; i < transactions.length; i++) {
        final tx = transactions[i];
        print("   $i: ${tx.category} (${tx.type}) - \$${tx.amount} - ${tx.date}");
      }
      print("=== CHECK COMPLETE ===\n");
    } catch (e) {
      print("❌ Error in Hive check: $e");
    }
  }

  // DEBUG METHOD: Test Hive persistence
  void _debugTestPersistence() async {
    print("\n=== HIVE PERSISTENCE TEST ===");
    try {
      final beforeCount = _hiveService.getAllTransactions().length;
      print("🔄 Adding test transaction...");

      final testTx = Transaction(
        id: 'persistence_test_${DateTime.now().millisecondsSinceEpoch}',
        amount: 99.99,
        category: 'PersistenceTest',
        date: DateTime.now(),
        type: 'expense',
        description: 'Test transaction for persistence',
      );

      await _hiveService.addTransaction(testTx);

      final afterCount = _hiveService.getAllTransactions().length;
      print("📊 Transactions before: $beforeCount, after: $afterCount");

      // Use the debug method from HiveService
      _hiveService.debugBoxStatus();

      print("=== TEST COMPLETE ===\n");

      // Reload transactions to update UI
      await _loadLocalTransactions();

    } catch (e) {
      print("❌ Error in persistence test: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    switch (_currentScreen) {
      case 'dashboard':
        screen = DashboardScreen(
          userName: _userName,
          expenses: _expensesAsExpenseObjects,
          onAddExpense: () => _navigateTo('add_expense'),
          onAddIncome: () => _navigateTo('add_income'),
          onViewExpenses: () => _navigateTo('view_expense'),
          onExpenseClick: (id) => _navigateTo('expense_detail', transactionId: id),
          onCategories: () => _navigateTo('categories'),
          onLogout: _handleLogout,
          onNavigate: _navigateTo,
          onDebugCheck: _debugCheckHiveStorage,
          onDebugTest: _debugTestPersistence,
        );
        break;
      case 'analytics': // NEW: Analytics screen
        screen = AnalyticsScreen(
          totalIncome: _totalIncome,
          totalExpenses: _totalExpenses,
          balance: _balance,
          monthlyIncome: _monthlyIncome,
          monthlyExpenses: _monthlyExpenses,
          monthlyBalance: _monthlyBalance,
          onBack: () => _navigateTo('dashboard'),
          onViewReports: () => _navigateTo('reports'),
        );
        break;
      case 'reports':
        screen = ReportsScreen(
          expenses: _expensesAsExpenseObjects,
          onBack: () => _navigateTo('dashboard'),
        );
        break;
      case 'add_expense':
        screen = AddExpenseScreen(
          onSave: (expense) {
            // Convert Expense back to Transaction
            final transaction = Transaction(
              id: expense.id,
              amount: expense.amount,
              category: expense.category,
              date: expense.date,
              type: 'expense',
              description: expense.notes ?? '',
            );
            _addTransaction(transaction);
          },
          onCancel: () => _navigateTo('dashboard'),
          categories: _categories,
        );
        break;
      case 'add_income':
        screen = AddIncomeScreen(
          onIncomeAdded: (category, amount) {
            final incomeTransaction = Transaction(
              id: 'income_${DateTime.now().millisecondsSinceEpoch}',
              amount: amount,
              category: category,
              date: DateTime.now(),
              type: 'income',
              description: 'Income from $category',
            );
            _addTransaction(incomeTransaction);
          },
          onCancel: () => _navigateTo('dashboard'),
        );
        break;
      case 'edit_expense':
        if (_selectedTransaction != null) {
          // Convert Transaction to Expense for editing
          final expenseForEditing = _transactionToExpense(_selectedTransaction!);
          screen = EditExpenseScreen(
            expense: expenseForEditing,
            onSave: (expenseId, updatedExpense) {
              // Convert Expense back to Transaction
              final updatedTransaction = Transaction(
                id: updatedExpense.id,
                amount: updatedExpense.amount,
                category: updatedExpense.category,
                date: updatedExpense.date,
                type: 'expense',
                description: updatedExpense.notes ?? '',
              );
              _updateTransaction(expenseId, updatedTransaction);
            },
            onCancel: () => _navigateTo('expense_detail', transactionId: _selectedTransactionId),
            categories: _categories,
          );
        } else {
          screen = _buildDashboardScreen();
        }
        break;
      case 'view_expense':
        screen = ViewExpensesScreen(
          expenses: _expensesAsExpenseObjects,
          onBack: () => _navigateTo('dashboard'),
          onExpenseClick: (id) => _navigateTo('expense_detail', transactionId: id),
        );
        break;
      case 'expense_detail':
        if (_selectedTransaction != null) {
          final expenseForDetail = _transactionToExpense(_selectedTransaction!);
          screen = ExpenseDetailScreen(
            expense: expenseForDetail,
            onBack: () => _navigateTo('view_expense'),
            onEdit: (id) => _navigateTo('edit_expense', transactionId: id),
            onDelete: _deleteTransaction,
          );
        } else {
          screen = _buildDashboardScreen();
        }
        break;
      case 'categories':
        screen = CategoriesScreen(
          categories: _categories,
          expenses: _expensesAsExpenseObjects,
          onBack: () => _navigateTo('dashboard'),
          onAddCategory: _addCategory,
        );
        break;
      default:
        screen = _buildDashboardScreen();
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: screen,
    );
  }

  // Helper method to build dashboard screen
  Widget _buildDashboardScreen() {
    return DashboardScreen(
      userName: _userName,
      expenses: _expensesAsExpenseObjects,
      onAddExpense: () => _navigateTo('add_expense'),
      onAddIncome: () => _navigateTo('add_income'),
      onViewExpenses: () => _navigateTo('view_expense'),
      onExpenseClick: (id) => _navigateTo('expense_detail', transactionId: id),
      onCategories: () => _navigateTo('categories'),
      onLogout: _handleLogout,
      onNavigate: _navigateTo,
      onDebugCheck: _debugCheckHiveStorage,
      onDebugTest: _debugTestPersistence,
    );
  }

  @override
  void dispose() {
    // Close Hive boxes when widget is disposed
    _hiveService.close();
    super.dispose();
  }
}