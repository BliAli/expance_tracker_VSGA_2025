import 'package:expense_tracker/services/category_service.dart';
import 'package:expense_tracker/services/transaction_service.dart';
import 'package:flutter/material.dart';
import '../models/category_model.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final TransactionService _transactionService = TransactionService();
  final CategoryService _categoryService = CategoryService();
  late Future<List<CategoryModel>> _categoriesFuture;

  final _amountController = TextEditingController();
  int? _selectedCategoryId;
  bool _isIncome = false;
  final DateTime _selectedDate = DateTime.now();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialCategory();
  }

  Future<void> _loadInitialCategory() async {
    try {
      final categories = await _categoryService.getCategories();
      if (categories.isNotEmpty && mounted) {
        setState(() {
          _selectedCategoryId = categories.first.id;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memuat kategori: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  Future<void> _addTransaction() async {
    final amount = double.tryParse(_amountController.text.trim());
    final description = _descriptionController.text.trim();

    if (amount == null || amount <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Jumlah harus berupa angka positif'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
      return;
    }

    if (_selectedCategoryId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Pilih kategori terlebih dahulu'),
            backgroundColor: Colors.red[600],
          ),
        );
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _transactionService.AddTransaction(
        categoryId: _selectedCategoryId!,
        amount: amount,
        isIncome: _isIncome,
        date: _selectedDate,
        description: description.isEmpty ? null : description,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaksi berhasil ditambahkan'),
            backgroundColor: Colors.green[600],
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menambahkan transaksi: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addNewCategory(String name) async {
    try {
      await _categoryService.addCategory(name);
      final categories = await _categoryService.getCategories();
      if (categories.isNotEmpty && mounted) {
        setState(() {
          _categoriesFuture = _categoryService.getCategories();
          _selectedCategoryId = categories.last.id;
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Kategori berhasil ditambahkan'),
            backgroundColor: Colors.green[600],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menambahkan kategori: ${e.toString().replaceAll('Exception: ', '')}',
            ),
            backgroundColor: Colors.red[600],
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Tambah Transaksi",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[800],
        elevation: 2,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: ModalRoute.of(context)!.animation!,
                curve: Curves.easeIn,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(20.0),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: 'Jumlah (Rp)',
                      prefixIcon: const Icon(Icons.money, color: Colors.blue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FutureBuilder<List<CategoryModel>>(
                          future: _categoryService.getCategories(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return DropdownButtonFormField<int>(
                                decoration: InputDecoration(
                                  labelText: 'Kategori',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                ),
                                value: null,
                                items: const [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('Memuat...'),
                                  ),
                                ],
                                onChanged: null,
                              );
                            }
                            if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            }

                            final categories = snapshot.data ?? [];
                            final validValue =
                                categories.any(
                                      (c) => c.id == _selectedCategoryId,
                                    )
                                    ? _selectedCategoryId
                                    : null;

                            return DropdownButtonFormField<int>(
                              decoration: InputDecoration(
                                labelText: 'Kategori',
                                prefixIcon: const Icon(
                                  Icons.category,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                filled: true,
                                fillColor: Colors.grey[50],
                              ),
                              value: validValue,
                              onChanged: (value) {
                                setState(() => _selectedCategoryId = value!);
                              },
                              items:
                                  categories.map((category) {
                                    return DropdownMenuItem<int>(
                                      value: category.id,
                                      child: Text(category.name),
                                    );
                                  }).toList(),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.blue),
                        tooltip: 'Tambah Kategori',
                        onPressed: () async {
                          final controller = TextEditingController();
                          await showDialog(
                            context: context,
                            builder:
                                (context) => FutureBuilder<List<CategoryModel>>(
                                  future: _categoryService.getCategories(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const AlertDialog(
                                        content: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    }
                                    final categories = snapshot.data ?? [];
                                    return AlertDialog(
                                      title: const Text('Tambah Kategori Baru'),
                                      content: TextField(
                                        controller: controller,
                                        decoration: InputDecoration(
                                          labelText: 'Nama Kategori',
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.pop(context),
                                          child: const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            final name = controller.text.trim();
                                            if (name.isNotEmpty) {
                                              if (categories.any(
                                                (cat) =>
                                                    cat.name.toLowerCase() ==
                                                    name.toLowerCase(),
                                              )) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: const Text(
                                                      'Kategori sudah ada!',
                                                    ),
                                                    backgroundColor:
                                                        Colors.red[600],
                                                  ),
                                                );
                                              } else {
                                                _addNewCategory(name);
                                                Navigator.pop(context);
                                              }
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: const Text(
                                                    'Nama kategori tidak boleh kosong',
                                                  ),
                                                  backgroundColor:
                                                      Colors.red[600],
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text('Tambah'),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi (Opsional)',
                      prefixIcon: const Icon(
                        Icons.description,
                        color: Colors.blue,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Pendapatan?'),
                    value: _isIncome,
                    activeColor: Colors.blue[800],
                    onChanged: (value) {
                      setState(() {
                        _isIncome = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                        onPressed: _addTransaction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                        ),
                        child: const Text(
                          'Simpan Transaksi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
}
