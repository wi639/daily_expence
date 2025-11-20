class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String? receiptImagePath;
  final String notes; // ADD NOTES FIELD

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    this.receiptImagePath,
    this.notes = '', // ADD WITH DEFAULT VALUE
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'category': category,
      'receiptImagePath': receiptImagePath,
      'notes': notes, // ADD TO MAP
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      category: map['category'],
      receiptImagePath: map['receiptImagePath'],
      notes: map['notes'] ?? '', // ADD WITH DEFAULT
    );
  }

  // Helper method to check if expense has receipt
  bool get hasReceipt => receiptImagePath != null;

  // Helper method to check if expense has notes
  bool get hasNotes => notes.isNotEmpty; // ADD THIS
}