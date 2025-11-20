class Budget {
  final String category;
  final double amount;
  final int year;
  final int month;

  Budget({
    required this.category,
    required this.amount,
    required this.year,
    required this.month,
  });

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'amount': amount,
      'year': year,
      'month': month,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      category: map['category'],
      amount: map['amount'],
      year: map['year'],
      month: map['month'],
    );
  }
}