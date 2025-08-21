import 'package:expense_tracker/models/transaction_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> AddTransaction({
    required int categoryId,
    required double amount,
    required bool isIncome,
    required DateTime date,
    String? description,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Pengguna belum login');
    try {
      await supabase.from('transactions').insert({
        'user_id': userId,
        'category_id': categoryId,
        'amount': amount,
        'is_income': isIncome,
        'date': date.toIso8601String(),
        'description': description,
      });
    } catch (e) {
      throw Exception('Gagal mengedit transaksi: $e');
    }
  }

  Future<List<TransactionModel>> getTransactions() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belom login');
    }

    try {
      final response = await supabase
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      return (response as List<dynamic>)
          .map((json) => TransactionModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat transaksi: $e');
    }
  }

  Future<void> editTransaction({
    required int transactionId,
    required int categoryId,
    required double amount,
    required bool isIncome,
    required DateTime date,
    String? description,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Pengguna belum login');
    try {
      await supabase
          .from('transactions')
          .update({
            'category_id': categoryId,
            'amount': amount,
            'is_income': isIncome,
            'date': date.toIso8601String(),
            'description': description,
          })
          .eq('id', transactionId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Gagal mengedit transaksi: $e');
    }
  }

  Future<void> deleteTransaction(int transactionId) async {
    try {
      await supabase.from('transactions').delete().eq('id', transactionId);
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }
}
