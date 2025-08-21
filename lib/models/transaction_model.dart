class TransactionModel {
  final int id;
  final String userId;
  final int categoryId;
  final double amount;
  final bool isIncome;
  final DateTime date;
  final String? description;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.isIncome,
    required this.date,
    required this.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as int,
      amount: (json['amount'] as num).toDouble(),
      isIncome: json['is_income'] as bool,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson () {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'is_income': isIncome,
      'date': date,
      'description': description
    };
  }
}
