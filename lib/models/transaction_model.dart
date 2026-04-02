import 'package:cloud_firestore/cloud_firestore.dart';
import 'transaction_enums.dart';

class Transaction {
  final String id;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String? note;
  final bool isRecurring;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
    this.isRecurring = false,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount,
      'type': type.name,
      'category': category.name,
      'date': Timestamp.fromDate(date),
      'note': note,
      'isRecurring': isRecurring,
    };
  }

  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      amount: (data['amount'] as num).toDouble(),
      type: TransactionType.values.byName(data['type']),
      category: TransactionCategory.values.byName(data['category']),
      date: (data['date'] as Timestamp).toDate(),
      note: data['note'],
      isRecurring: data['isRecurring'] ?? false,
    );
  }

  Transaction copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? date,
    String? note,
    bool? isRecurring,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }
}
