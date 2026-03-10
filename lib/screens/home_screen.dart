import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../utils/app_theme.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // ── Data ──────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _items = [
    {'expense': Expense(id: '4', title: 'Rent',             amount: 5000.00), 'date': 'Mar 3'},
    {'expense': Expense(id: '2', title: 'Electricity Bill', amount: 1240.00), 'date': 'Mar 8'},
    {'expense': Expense(id: '1', title: 'Groceries',       amount: 850.00),  'date': 'Mar 10'},
    {'expense': Expense(id: '5', title: 'Transport',        amount: 320.00),  'date': 'Mar 16'},
    {'expense': Expense(id: '3', title: 'Coffee',           amount: 150.00),  'date': 'Mar 18'},
  ];

  int _tab = 0; // 0 = Expense List  |  1 = Empty State

  // ── Computed ──────────────────────────────────────────────────────────────
  double get _total => _items.fold(0.0, (s, e) => s + (e['expense'] as Expense).amount);

  String get _totalStr => _total
      .toStringAsFixed(2)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  Color _catColor(int index) => kCatColors[index % kCatColors.length];

  // ── Navigation ────────────────────────────────────────────────────────────
  Future<void> _goAdd() async {
    final res = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
        settings: const RouteSettings(arguments: AddExpenseArgs()),
      ),
    );
    if (res != null && mounted) {
      setState(() {
        _items.add({'expense': Expense.fromMap(res), 'date': 'Mar ${DateTime.now().day}'});
        _tab = 0;
      });
      _snack('✅ Added: ${res['title']} • ₱${(res['amount'] as double).toStringAsFixed(2)}', kGreen);
    }
  }

  Future<void> _goEdit(int i) async {
    final res = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
        settings: RouteSettings(
          arguments: AddExpenseArgs(expense: _items[i]['expense'] as Expense),
        ),
      ),
    );
    if (res != null && mounted) {
      setState(() => _items[i]['expense'] = Expense.fromMap(res));
      _snack('✏️ Updated: ${(_items[i]['expense'] as Expense).title}', kCoral);
    }
  }

  Future<void> _goDelete(int i) async {
    final title = (_items[i]['expense'] as Expense).title;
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
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF555566))),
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
      setState(() => _items.removeAt(i));
      _snack('🗑️ Deleted: $title', kRed);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 3),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          // Diagonal coral blob — top right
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
                _buildHeader(),
                _buildHeroCard(),
                const SizedBox(height: 14),
                _buildTabSwitcher(),
                const SizedBox(height: 16),
                // RECENT row — list tab + has items
                if (_tab == 0 && _items.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('RECENT',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF555566),
                                letterSpacing: 1.5)),
                        Text('${_items.length} entries',
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF555566))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Expanded(
                  child: _tab == 0
                      ? (_items.isEmpty ? _buildEmptyState() : _buildList())
                      : _buildEmptyState(),
                ),
                _buildFAB(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: RichText(
          text: const TextSpan(
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white,
                letterSpacing: -0.5),
            children: [
              TextSpan(text: 'Spend'),
              TextSpan(text: '.', style: TextStyle(color: kCoral)),
            ],
          ),
        ),
      );

  // ── Hero card ─────────────────────────────────────────────────────────────
  Widget _buildHeroCard() => Padding(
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
                  style: TextStyle(
                      color: Colors.white70, fontSize: 11,
                      fontWeight: FontWeight.w600, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text('₱$_totalStr',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 36,
                      fontWeight: FontWeight.w800, letterSpacing: -1)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _heroTag('${_items.length} items'),
                  const SizedBox(width: 8),
                  _heroTag('This month'),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _heroTag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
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
          child: Row(
            children: [
              _tabBtn('Expense List', 0),
              _tabBtn('Empty State', 1),
            ],
          ),
        ),
      );

  Widget _tabBtn(String label, int index) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tab = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              gradient: _tab == index ? kHeroGradient : null,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: _tab == index ? Colors.white : const Color(0xFF555566),
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
          ),
        ),
      );

  // ── Expense list ──────────────────────────────────────────────────────────
  Widget _buildList() => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final expense = _items[i]['expense'] as Expense;
          final date    = _items[i]['date'] as String;
          final color   = _catColor(i);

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
                      onTap: () => _goEdit(i),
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
                            onTap: () => _goEdit(i),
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
                            onTap: () => _goDelete(i),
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
        },
      );

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 8),
            const Text('Tap the button below to add one.',
                style: TextStyle(fontSize: 14, color: Color(0xFF555566))),
          ],
        ),
      );

  // ── FAB ───────────────────────────────────────────────────────────────────
  Widget _buildFAB() => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Center(
          child: GestureDetector(
            onTap: _goAdd,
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