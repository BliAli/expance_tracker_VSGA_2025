import 'package:expense_tracker/models/category_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoryService {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> addCategory(String categoryName) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna Belom Login');
    }
    try {
      await supabase.from('categories').insert({
        'user_id': userId,
        'name': categoryName,
      });
    } catch (e) {
      throw Exception('Gagal Menambahkan Category');
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna Belom Login');
    }
    final respose = await supabase
        .from('categories')
        .select()
        .eq('user_id', userId)
        .order('name');
    return (respose as List)
        .map((json) => CategoryModel.fromJson(json))
        .toList();
  }

  Future<void> deleteCateogory(int idCategory) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna Belom Login');
    }
    try {
      await supabase
          .from('categories')
          .delete()
          .eq('id', idCategory)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Gagal menghapus category');
    }
  }

  Future<void> editCategory({
    required int idCategory,
    required String newCategory,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna Belom Login');
    }
    try {
      await supabase
          .from('categories')
          .update({'name': newCategory})
          .eq('id', idCategory)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Gagal mengedit category');
    }
  }
}
