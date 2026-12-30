
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PocketTrack',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2457D6),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F6FA),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class Transaction {
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final bool isIncome;

  Transaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.isIncome,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Transaction> transactions = [
    Transaction(
      title: 'Monthly Salary',
      category: 'Salary',
      amount: 180000,
      date: DateTime.now(),
      isIncome: true,
    ),
    Transaction(
      title: 'Grocery Shopping',
      category: 'Food',
      amount: 12500,
      date: DateTime.now(),
      isIncome: false,
    ),
    Transaction(
      title: 'Internet Subscription',
      category: 'Bills',
      amount: 5000,
      date: DateTime.now().subtract(const Duration(days: 1)),
      isIncome: false,
    ),
  ];

  String selectedFilter = 'All';

  double get totalIncome => transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpenses => transactions
      .where((t) => !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpenses;

  List<Transaction> get filteredTransactions {
    if (selectedFilter == 'Income') {
      return transactions.where((t) => t.isIncome).toList();
    }
    if (selectedFilter == 'Expense') {
      return transactions.where((t) => !t.isIncome).toList();
    }
    return transactions;
  }

  final currencyFormat = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  void addTransaction(Transaction transaction) {
    setState(() {
      transactions.insert(0, transaction);
    });
  }

  void deleteTransaction(Transaction transaction) {
    final index = transactions.indexOf(transaction);

    setState(() {
      transactions.remove(transaction);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${transaction.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              transactions.insert(
                index.clamp(0, transactions.length),
                transaction,
              );
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet_rounded,
                color: Color(0xFF2457D6)),
            SizedBox(width: 10),
            Text(
              'PocketTrack',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Welcome to PocketTrack!')),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<Transaction>(
            context,
            MaterialPageRoute(
              builder: (_) => const AddTransactionScreen(),
            ),
          );
          if (result != null) addTransaction(result);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add transaction'),
        backgroundColor: const Color(0xFF2457D6),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 100),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good day!',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Here is your financial overview.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 22),
                  _balanceCard(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          'Income',
                          totalIncome,
                          Icons.trending_up,
                          const Color(0xFF168653),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _summaryCard(
                          'Expenses',
                          totalExpenses,
                          Icons.trending_down,
                          const Color(0xFFE05252),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transactions',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${filteredTransactions.length} records',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _filterBar(),
                  const SizedBox(height: 12),
                  if (filteredTransactions.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(
                          child: Text('No transactions found.'),
                        ),
                      ),
                    ),
                  ...filteredTransactions.map((transaction) {
                    return Dismissible(
                      key: ObjectKey(transaction),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.only(right: 20),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) =>
                          deleteTransaction(transaction),
                      child: _transactionTile(transaction),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _balanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2457D6), Color(0xFF153A91)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL BALANCE',
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            currencyFormat.format(balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Icon(Icons.shield_outlined,
                  color: Colors.white70, size: 17),
              SizedBox(width: 7),
              Text(
                'Your money, organized in one place.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 7),
                Text(
                  title,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                currencyFormat.format(amount),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterBar() {
    return Row(
      children: ['All', 'Income', 'Expense'].map((filter) {
        final active = selectedFilter == filter;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: Center(child: Text(filter)),
              selected: active,
              showCheckmark: false,
              onSelected: (_) {
                setState(() => selectedFilter = filter);
              },
              selectedColor: const Color(0xFFDCE6FF),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _transactionTile(Transaction transaction) {
    final color = transaction.isIncome
        ? const Color(0xFF168653)
        : const Color(0xFFE05252);

    IconData icon;
    switch (transaction.category) {
      case 'Food':
        icon = Icons.restaurant_outlined;
        break;
      case 'Transport':
        icon = Icons.directions_car_outlined;
        break;
      case 'Shopping':
        icon = Icons.shopping_bag_outlined;
        break;
      case 'Bills':
        icon = Icons.receipt_long_outlined;
        break;
      case 'Salary':
        icon = Icons.work_outline;
        break;
      default:
        icon = Icons.category_outlined;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(25),
          child: Icon(icon, color: color),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${transaction.category} • ${DateFormat('dd MMM yyyy').format(transaction.date)}',
        ),
        trailing: Text(
          '${transaction.isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  bool isIncome = false;
  String category = 'Food';
  DateTime selectedDate = DateTime.now();

  final List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Salary',
    'Other',
  ];

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void saveTransaction() {
    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.trim());

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid title and amount greater than zero.'),
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();

    Navigator.pop(
      context,
      Transaction(
        title: title,
        category: category,
        amount: amount,
        date: selectedDate,
        isIncome: isIncome,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Transaction',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Record your money activity',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add the details below to update your financial overview.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Transaction type',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _typeButton('Expense', false),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _typeButton('Income', true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Transaction title',
                      hintText: 'e.g. Lunch or Monthly salary',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d*'),
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Amount (₦)',
                      hintText: 'Enter amount',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: categories.map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Transaction date',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      DateFormat('dd MMMM yyyy').format(selectedDate),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saveTransaction,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Save transaction'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2457D6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(17),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String label, bool income) {
    final active = isIncome == income;
    return FilledButton.tonal(
      onPressed: () => setState(() => isIncome = income),
      style: FilledButton.styleFrom(
        backgroundColor: active
            ? (income
                ? const Color(0xFFDDF5E9)
                : const Color(0xFFFFE5E5))
            : Colors.white,
        foregroundColor: active
            ? (income
                ? const Color(0xFF168653)
                : const Color(0xFFE05252))
            : Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(label),
    );
  }
}