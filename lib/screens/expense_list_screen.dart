import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../utils/app_theme.dart';
import 'add_expense_screen.dart';

// ─────────────────────────────────────────────
// DUMMY DATA
// ─────────────────────────────────────────────
final List<Map<String, dynamic>> _dummyExpenses = [
  {'expense': Expense(id: '2', title: 'Electricity Bill', amount: 1240.00), 'date': 'Mar 4'},
  {'expense': Expense(id: '1', title: 'Groceries',       amount: 850.00),  'date': 'Mar 5'},
  {'expense': Expense(id: '4', title: 'Rent',             amount: 5000.00), 'date': 'Mar 7'},
  {'expense': Expense(id: '3', title: 'Coffee',           amount: 150.00),  'date': 'Mar 7'},
  {'expense': Expense(id: '5', title: 'Transport',        amount: 320.00),  'date': 'Mar 15'},
];

// ─────────────────────────────────────────────
// PART A — Reusable ExpenseItem widget
// ─────────────────────────────────────────────
class ExpenseItem extends StatelessWidget {
  final Expense expense;
  final String date;
  final Color color;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ExpenseItem({
    super.key,
    required this.expense,
    required this.date,
    required this.color,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kCardBorder),
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left colour bar
            Container(width: 3, color: color),
            Expanded(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                onTap: onEdit,
                leading: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconFor(expense.title), color: color, size: 20),
                ),
                title: Text(expense.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(date,
                    style: const TextStyle(
                        color: Color(0xFF555566), fontSize: 11)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('₱${expense.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800, fontSize: 13)),
                    const SizedBox(width: 8),
                    // Edit
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22232E),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFF2E2F3D)),
                        ),
                        child: const Icon(Icons.edit_outlined,
                            size: 14, color: Color(0xFF555566)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Delete
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: kRed.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: kRed.withOpacity(0.25)),
                        ),
                        child: const Icon(Icons.delete_outline,
                            size: 14, color: kRed),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PART C — Empty State widget
// ─────────────────────────────────────────────
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: kHeroGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.receipt_long, size: 52, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text('No expenses yet!',
              style: TextStyle(fontSize: 20,
                  fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 8),
          const Text('Tap the button below to add one.',
              style: TextStyle(fontSize: 14, color: Color(0xFF555566))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PART B — ExpenseListScreen
// ─────────────────────────────────────────────
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});
  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  List<Map<String, dynamic>> _items = List.from(_dummyExpenses);
  int _tabIndex = 0;

  double get _total =>
      _items.fold(0.0, (s, e) => s + (e['expense'] as Expense).amount);

  String get _totalFormatted => _total
      .toStringAsFixed(2)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  Color _catColor(int i) => kCatColors[i % kCatColors.length];

  // ── Add ───────────────────────────────────────────────────────────────────
  Future<void> _openAddScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
        settings: const RouteSettings(arguments: AddExpenseArgs()),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _items.add({
          'expense': Expense.fromMap(result),
          'date': 'Mar ${DateTime.now().day}',
        });
        _tabIndex = 0;
      });
    }
  }

  // ── Edit ──────────────────────────────────────────────────────────────────
  Future<void> _openEditScreen(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
        settings: RouteSettings(
          arguments: AddExpenseArgs(
              expense: _items[index]['expense'] as Expense),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => _items[index]['expense'] = Expense.fromMap(result));
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<void> _deleteExpense(int index) async {
    final title = (_items[index]['expense'] as Expense).title;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Expense',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        content: Text('Remove "$title"?',
            style: const TextStyle(color: Color(0xFF555566))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF555566))),
          ),
          Container(
            decoration: BoxDecoration(
              color: kRed.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: kRed, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _items.removeAt(index));
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          // Coral blob — top right
          Positioned(
            top: -70, right: -70,
            child: Transform.rotate(
              angle: 0.52,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  gradient: kHeroGradient,
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 26,
                          fontWeight: FontWeight.w800, color: Colors.white,
                          letterSpacing: -0.5),
                      children: [
                        TextSpan(text: 'Spend'),
                        TextSpan(text: '.', style: TextStyle(color: kCoral)),
                      ],
                    ),
                  ),
                ),
                // Total card
                _buildTotalCard(),
                const SizedBox(height: 14),
                // Tab switcher
                _buildTabSwitcher(),
                const SizedBox(height: 16),
                // RECENT row
                if (_tabIndex == 0 && _items.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('RECENT',
                            style: TextStyle(fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF555566), letterSpacing: 1.5)),
                        Text('${_items.length} entries',
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF555566))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                // Content
                Expanded(
                  child: _tabIndex == 0
                      ? (_items.isEmpty
                          ? const EmptyStateWidget()
                          : _buildList())
                      : const EmptyStateWidget(),
                ),
                // Add button
                _buildAddButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Total card ────────────────────────────────────────────────────────────
  Widget _buildTotalCard() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: kHeroGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('TOTAL SPENT',
                  style: TextStyle(color: Colors.white70, fontSize: 11,
                      fontWeight: FontWeight.w600, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text('₱$_totalFormatted',
                  style: const TextStyle(color: Colors.white, fontSize: 36,
                      fontWeight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(height: 12),
              Row(children: [
                _chip('${_items.length} items'),
                const SizedBox(width: 8),
                _chip('This month'),
              ]),
            ],
          ),
        ),
      );

  Widget _chip(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white,
                fontSize: 12, fontWeight: FontWeight.w500)),
      );

  // ── Tab switcher ──────────────────────────────────────────────────────────
  Widget _buildTabSwitcher() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kCardBorder),
          ),
          child: Row(children: [
            _tabBtn('Expense List', 0),
            _tabBtn('Empty State', 1),
          ]),
        ),
      );

  Widget _tabBtn(String label, int index) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tabIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              gradient: _tabIndex == index ? kHeroGradient : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: _tabIndex == index
                          ? Colors.white
                          : const Color(0xFF555566),
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),
        ),
      );

  // ── List ──────────────────────────────────────────────────────────────────
  Widget _buildList() => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => ExpenseItem(
          expense: _items[i]['expense'] as Expense,
          date:    _items[i]['date'] as String,
          color:   _catColor(i),
          onEdit:  () => _openEditScreen(i),
          onDelete: () => _deleteExpense(i),
        ),
      );

  // ── Add button ────────────────────────────────────────────────────────────
  Widget _buildAddButton() => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Center(
          child: GestureDetector(
            onTap: _openAddScreen,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: kHeroGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            ),
          ),
        ),
      );
}