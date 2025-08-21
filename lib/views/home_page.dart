import 'package:expense_tracker/auth/auth_service.dart';
import 'package:expense_tracker/models/category_model.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/services/category_service.dart';
import 'package:expense_tracker/services/transaction_service.dart';
import 'package:expense_tracker/views/add_transaction_page.dart';
import 'package:expense_tracker/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final TransactionService _transactionService = TransactionService();
  final CategoryService _categoryService = CategoryService();
  late Future<List<TransactionModel>> _transactionsFuture;
  late Future<List<CategoryModel>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = _fetchTransactions();
    _categoriesFuture = _categoryService.getCategories();
  }

  Future<List<TransactionModel>> _fetchTransactions() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];
    final response = await Supabase.instance.client
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);
    return (response as List)
        .map((json) => TransactionModel.fromJson(json))
        .toList();
  }

  void _deleteTransaction(int id) async {
    try {
      await _transactionService.deleteTransaction(id);
      setState(() {
        _transactionsFuture = _fetchTransactions();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi berhasil dihapus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus transaksi: $e')));
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Expense Tracker",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[800],
        elevation: 2,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Keluar',
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/about');
            },
            icon: const Icon(Icons.info_outline, color: Colors.white),
            tooltip: 'Tentang',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header untuk ringkasan
          Container(
            padding: const EdgeInsets.all(16.0),
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: FutureBuilder<List<TransactionModel>>(
              future: _transactionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final transactions = snapshot.data ?? [];
                double totalIncome = transactions
                    .where((t) => t.isIncome == true)
                    .fold(0, (sum, t) => sum + t.amount);
                double totalExpense = transactions
                    .where((t) => t.isIncome == false)
                    .fold(0, (sum, t) => sum + t.amount);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryCard(
                      title: 'Pendapatan',
                      amount: totalIncome,
                      color: Colors.green[600]!,
                    ),
                    _buildSummaryCard(
                      title: 'Pengeluaran',
                      amount: totalExpense,
                      color: Colors.red[600]!,
                    ),
                  ],
                );
              },
            ),
          ),
          // Daftar transaksi
          Expanded(
            child: FutureBuilder<List<CategoryModel>>(
              future: _categoriesFuture,
              builder: (context, categorySnapshot) {
                if (categorySnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (categorySnapshot.hasError) {
                  return Center(
                    child: Text('Error: ${categorySnapshot.error}'),
                  );
                }
                final categories = categorySnapshot.data ?? [];
                final categoryMap = {
                  for (var cat in categories) cat.id: cat.name,
                };

                return FutureBuilder<List<TransactionModel>>(
                  future: _transactionsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    final transactions = snapshot.data ?? [];
                    return AnimatedList(
                      initialItemCount: transactions.length,
                      itemBuilder: (context, index, animation) {
                        final transaction = transactions[index];
                        return FadeTransition(
                          opacity: animation,
                          child: TransactionCard(
                            transaction: transaction,
                            categoryName:
                                categoryMap[transaction.categoryId] ?? '-',
                            onDelete: () => _deleteTransaction(transaction.id),
                            onChanged: () {
                              setState(() {
                                _transactionsFuture = _fetchTransactions();
                                _categoriesFuture =
                                    _categoryService.getCategories();
                              });
                            },
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionPage()),
          );
          if (result == true) {
            setState(() {
              _transactionsFuture = _fetchTransactions();
              _categoriesFuture = _categoryService.getCategories();
            });
          }
        },
        backgroundColor: Colors.blue[800],
        elevation: 6,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${amount.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
